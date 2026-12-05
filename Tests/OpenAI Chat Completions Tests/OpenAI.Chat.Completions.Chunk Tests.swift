import OpenAI_Chat_Completions
import IETF_RFC_8259
import Testing

extension OpenAI.Chat.Completions.Chunk {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension OpenAI.Chat.Completions.Chunk.Test.Unit {
    @Test
    func `the reference stream's events decode to three chunks and the end`() throws {
        var events: [Completions.Stream.Event] = []
        for data in Reference.Streaming.events { events.append(try .init(data: data)) }

        func chunk(_ delta: Completions.Chunk.Delta, _ finish: Completions.Finish? = nil) -> Completions.Stream.Event {
            .chunk(
                .init(
                    id: "chatcmpl-123",
                    created: 1_694_268_190,
                    model: "gpt-6.2-astra",
                    choices: [.init(index: 0, delta: delta, finishReason: finish)]
                )
            )
        }
        let expected: [Completions.Stream.Event] = [
            chunk(.init(role: .assistant, content: "")),
            chunk(.init(content: "Hello")),
            chunk(.init(), .stop),
            .done,
        ]
        #expect(events == expected)
    }

    @Test
    func `a reference chunk encodes back to the same JSON without system_fingerprint, logprobs and obfuscation`() throws {
        let expected = [
            #"{"id":"chatcmpl-123","object":"chat.completion.chunk","created":1694268190,"model":"gpt-6.2-astra","choices":[{"index":0,"delta":{"role":"assistant","content":""},"finish_reason":null}]}"#,
            #"{"id":"chatcmpl-123","object":"chat.completion.chunk","created":1694268190,"model":"gpt-6.2-astra","choices":[{"index":0,"delta":{"content":"Hello"},"finish_reason":null}]}"#,
            #"{"id":"chatcmpl-123","object":"chat.completion.chunk","created":1694268190,"model":"gpt-6.2-astra","choices":[{"index":0,"delta":{},"finish_reason":"stop"}]}"#,
            "[DONE]",
        ]
        for (data, expected) in zip(Reference.Streaming.events, expected) {
            #expect(try Completions.Stream.Event(data: data).data == expected)
        }
        let chunk = try Completions.Chunk(bytes: bytes(Reference.Streaming.chunk))
        #expect(text(chunk.bytes) == expected.first)
    }

    @Test
    func `the end of the stream is the data [DONE]`() throws {
        #expect(Completions.Stream.done == "[DONE]")
        #expect(try Completions.Stream.Event(data: "[DONE]") == .done)
        #expect(Completions.Stream.Event.done.data == "[DONE]")
    }

    @Test
    func `tool-call deltas encode back to the same JSON`() throws {
        let data =
            #"{"id":"chatcmpl-1","object":"chat.completion.chunk","created":1,"model":"m","choices":[{"index":0,"delta":{"role":"assistant","tool_calls":[{"index":0,"id":"call_abc123","type":"function","function":{"name":"get_current_weather","arguments":""}},{"index":1,"function":{"arguments":"{}"}}]},"finish_reason":null}]}"#
        #expect(try Completions.Stream.Event(data: data).data == data)
    }

    @Test
    func `the final chunk of a stream asked for usage has no choices and the usage`() throws {
        let data =
            #"{"id":"chatcmpl-1","object":"chat.completion.chunk","created":1,"model":"m","choices":[],"usage":{"prompt_tokens":19,"completion_tokens":10,"total_tokens":29}}"#
        let chunk = try Completions.Chunk(bytes: bytes(data))
        #expect(chunk.choices.isEmpty)
        #expect(chunk.usage == .init(promptTokens: 19, completionTokens: 10, totalTokens: 29))
        #expect(text(chunk.bytes) == data)
    }
}

extension OpenAI.Chat.Completions.Chunk.Test.`Edge Case` {
    @Test
    func `a chunk before the last of a stream asked for usage has a null usage`() throws {
        let data =
            #"{"id":"chatcmpl-1","object":"chat.completion.chunk","created":1,"model":"m","choices":[{"index":0,"delta":{"content":"Hi"},"finish_reason":null}],"usage":null}"#
        #expect(try Completions.Chunk(bytes: bytes(data)).usage == nil)
    }

    @Test
    func `a field the types do not know is ignored, and object may be absent`() throws {
        let data =
            #"{"id":"c","created":1,"model":"m","zz_new":1,"choices":[{"index":0,"delta":{"zz_new":1},"finish_reason":null}]}"#
        let expected = Completions.Chunk(id: "c", created: 1, model: "m", choices: [.init(index: 0, delta: .init())])
        #expect(try Completions.Chunk(bytes: bytes(data)) == expected)
    }

    @Test
    func `text that is not JSON is refused`() {
        #expect(throws: Completions.Decode.Error.self) {
            try Completions.Chunk(bytes: bytes("{"))
        }
    }
}
