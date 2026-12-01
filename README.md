# openai-com-chat-completions

Use this package when you talk to a model through OpenAI's Chat Completions API, or through one of the many providers that serve the same format. It describes the wire format of `POST /v1/chat/completions` as OpenAI's API reference at https://platform.openai.com/docs/api-reference/chat gives it: the request, the answer, the streamed chunk and the error body, each read from and written to JSON through swift-rfc-8259. It names the address, the method and the key header. It does not send anything, and it does not split a stream into events: an HTTP client and a server-sent-events reader do that. Start from `OpenAI.Chat.Completions.Request`.

## Laws

- `Request`, `Completion`, `Chunk` and `Error` each read with `init(bytes:)` or `init(json:)` and write with `bytes` or `json`. Reading throws `Decode.Error`: the text is not JSON, a required field is missing, or a field has another type.
- The types hold the fields named here and no others. On reading, a field the types do not know is ignored, and a null field is an absent one. So what a value writes is the JSON it was read from, with its members in the reference's order, less the fields the types do not hold.
- `Request.json` has `model`, `messages`, `tools`, `tool_choice`, `stream`, `stream_options`, `max_completion_tokens` and `temperature`, in that order. A field without a value is left out.
- A `Message` is `developer`, `system`, `user`, `assistant` or `tool`; any other role is refused. Content is one text or a list of parts, and a part is a text or an image URL; any other part is refused. An assistant message holds text only, and always writes `content`, as null when there is none.
- A `Tool` is a function: `{"type":"function","function":{…}}` with `name`, `description` and `parameters`. The parameters are a JSON Schema, kept as the JSON value they are. A `Tool.Call` keeps its arguments as the text the model wrote; that text may not be valid JSON. A tool or a tool call of another type than `function` is refused.
- `Completion.json` and `Chunk.json` have `id`, `object`, `created`, `model`, `choices` and `usage`, in that order. `object` is written as `chat.completion` or `chat.completion.chunk`; on reading it may be absent, and any other value is refused. `created` is a `Cardinal` of seconds since the Unix epoch.
- Token counts (`Usage`, `max_completion_tokens`) are `Cardinal`s and positions (`index` of a choice or of a tool-call delta) are `Ordinal`s, so a negative number or a fraction in these fields is refused.
- A `Finish` reason keeps the text it came as, so a reason another provider sends, and the reference does not name, still reads.
- A `Chunk.Choice` always writes `finish_reason`, as null until the choice ends. A `Chunk.Delta` leaves out what it does not have. A chunk without usage leaves `usage` out, where a stream that was asked for usage sends `"usage": null`.
- `Stream.Event(data:)` reads the data of one server-sent event: `[DONE]` is `.done`, anything else is a chunk.
- `Tool.Call.join(_:)` takes the tool-call deltas of one choice in the order they came. Deltas with the same index are one call: its id is the first id among them, its name and its arguments are theirs joined in order. The calls come back ordered by index. A call with no id or no name throws.
- `Error` is the object under `error`: `message`, `type`, `param` and `code`. It writes `param` and `code` as null when there is none.
- `Address.openAI` is the host `api.openai.com`, an RFC 3986 `URI.Host`, and the URL path `/v1/chat/completions`; another provider's address is another `Address`. The method is `POST`. The key goes in the header `Authorization.header`, with the value `Authorization.bearer(_:)`.
