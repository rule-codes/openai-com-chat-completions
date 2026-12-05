import OpenAI_Chat_Completions
import IETF_RFC_8259
import Testing

extension OpenAI.Chat.Completions.Completion {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension OpenAI.Chat.Completions.Completion.Test.Unit {
    @Test
    func `the reference's default answer encodes back to the same JSON without the fields the types do not hold`() throws {
        let completion = try Completions.Completion(bytes: bytes(Reference.Default.response))
        let expected = #"""
            {
              "id": "chatcmpl-B9MBs8CjcvOU2jLn4n570S5qMJKcT",
              "object": "chat.completion",
              "created": 1741569952,
              "model": "gpt-6.2-astra",
              "choices": [
                {
                  "index": 0,
                  "message": {
                    "role": "assistant",
                    "content": "Hello! How can I assist you today?"
                  },
                  "finish_reason": "stop"
                }
              ],
              "usage": {
                "prompt_tokens": 19,
                "completion_tokens": 10,
                "total_tokens": 29
              }
            }
            """#
        #expect(completion.json == (try json(expected)))
        #expect(completion.choices.first?.finishReason == .stop)
        #expect(completion.usage == .init(promptTokens: 19, completionTokens: 10, totalTokens: 29))
    }

    @Test
    func `the reference's functions answer keeps the tool call, its arguments as text, and the null content`() throws {
        let completion = try Completions.Completion(bytes: bytes(Reference.Functions.response))
        let expected = #"""
            {
              "id": "chatcmpl-abc123",
              "object": "chat.completion",
              "created": 1699896916,
              "model": "gpt-5.6-terra",
              "choices": [
                {
                  "index": 0,
                  "message": {
                    "role": "assistant",
                    "content": null,
                    "tool_calls": [
                      {
                        "id": "call_abc123",
                        "type": "function",
                        "function": {
                          "name": "get_current_weather",
                          "arguments": "{\n\"location\": \"Boston, MA\"\n}"
                        }
                      }
                    ]
                  },
                  "finish_reason": "tool_calls"
                }
              ],
              "usage": {
                "prompt_tokens": 82,
                "completion_tokens": 17,
                "total_tokens": 99
              }
            }
            """#
        #expect(completion.json == (try json(expected)))
        let choice = try #require(completion.choices.first)
        #expect(choice.message.content == nil)
        let call = Completions.Tool.Call(
            id: "call_abc123",
            name: "get_current_weather",
            arguments: "{\n\"location\": \"Boston, MA\"\n}"
        )
        #expect(choice.message.toolCalls == [call])
        #expect(choice.finishReason == .toolCalls)
    }

    @Test(arguments: [
        Reference.Default.response, Reference.Image.response, Reference.Functions.response, Reference.Logprobs.response,
    ])
    func `every reference answer decodes, and what it encodes decodes to the same answer`(example: String) throws {
        let completion = try Completions.Completion(bytes: bytes(example))
        #expect(try Completions.Completion(bytes: completion.bytes) == completion)

        let original = try json(example)
        let written = completion.json
        #expect(written["id"] == original["id"])
        #expect(written["created"] == original["created"])
        #expect(written["model"] == original["model"])
        #expect(written["choices"]?[0]?["message"]?["content"] == original["choices"]?[0]?["message"]?["content"])
        #expect(written["usage"]?["total_tokens"] == original["usage"]?["total_tokens"])
    }
}

extension OpenAI.Chat.Completions.Completion.Test.`Edge Case` {
    @Test
    func `a field the types do not know is ignored`() throws {
        let known =
            #"{"id":"c","object":"chat.completion","created":1,"model":"m","choices":[{"index":0,"message":{"role":"assistant","content":"Hi"},"finish_reason":"stop"}],"usage":{"prompt_tokens":1,"completion_tokens":1,"total_tokens":2}}"#
        let unknown =
            #"{"zz_new":{"a":[1,2]},"id":"c","object":"chat.completion","created":1,"model":"m","choices":[{"index":0,"zz_new":1,"message":{"role":"assistant","zz_new":"x","content":"Hi"},"finish_reason":"stop"}],"usage":{"prompt_tokens":1,"completion_tokens":1,"total_tokens":2,"zz_new":null},"zz_other":true}"#
        let fromKnown = try Completions.Completion(bytes: bytes(known))
        let fromUnknown = try Completions.Completion(bytes: bytes(unknown))
        #expect(fromUnknown == fromKnown)
    }

    @Test
    func `a finish reason the reference does not name is kept`() throws {
        let body =
            #"{"id":"c","object":"chat.completion","created":1,"model":"m","choices":[{"index":0,"message":{"role":"assistant","content":"Hi"},"finish_reason":"eos"}]}"#
        let completion = try Completions.Completion(bytes: bytes(body))
        #expect(completion.choices.first?.finishReason == .init(rawValue: "eos"))
        #expect(text(completion.bytes) == body)
    }

    @Test
    func `another object type is refused`() {
        let body = #"{"id":"c","object":"chat.completion.chunk","created":1,"model":"m","choices":[]}"#
        #expect(throws: Completions.Decode.Error.mismatch("object")) {
            try Completions.Completion(bytes: bytes(body))
        }
    }
}
