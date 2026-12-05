import OpenAI_Chat_Completions
import IETF_RFC_8259
import Testing

extension OpenAI.Chat.Completions.Request {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension OpenAI.Chat.Completions.Request.Test.Unit {
    @Test(arguments: [Reference.Default.request, Reference.Streaming.request])
    func `a reference request of known fields only decodes, and encodes back to the same JSON`(example: String) throws {
        let request = try Completions.Request(bytes: bytes(example))
        #expect(request.json == (try json(example)))
        #expect(try json(text(request.bytes)) == (try json(example)))
    }

    @Test
    func `the reference's default request is a developer and a user message`() throws {
        let request = try Completions.Request(bytes: bytes(Reference.Default.request))
        let expected = Completions.Request(
            model: "gpt-6.2-astra",
            messages: [.developer("You are a helpful assistant."), .user("Hello!")]
        )
        #expect(request == expected)
    }

    @Test
    func `the reference's streaming request asks for a stream`() throws {
        #expect(try Completions.Request(bytes: bytes(Reference.Streaming.request)).stream == true)
    }

    @Test
    func `the reference's functions request encodes back to the same JSON without reasoning_effort`() throws {
        let request = try Completions.Request(bytes: bytes(Reference.Functions.request))
        var expected = try #require(try json(Reference.Functions.request).object)
        expected["reasoning_effort"] = nil
        #expect(request.json == .object(expected))

        let tool = try #require(request.tools?.first)
        #expect(tool.name == "get_current_weather")
        #expect(tool.description == "Get the current weather in a given location")
        #expect(tool.parameters?["required"] == ["location"])
        #expect(request.toolChoice == .auto)
    }

    @Test
    func `the reference's image request encodes back to the same JSON without max_tokens`() throws {
        let request = try Completions.Request(bytes: bytes(Reference.Image.request))
        var expected = try #require(try json(Reference.Image.request).object)
        expected["max_tokens"] = nil
        #expect(request.json == .object(expected))

        guard case .user(.parts(let parts)) = request.messages.first else {
            Issue.record("the content is not a list of parts")
            return
        }
        #expect(parts.first == .text("What is in this image?"))
    }

    @Test
    func `the reference's logprobs request encodes back to its model and messages`() throws {
        let request = try Completions.Request(bytes: bytes(Reference.Logprobs.request))
        #expect(request.json == (try json(#"{"model":"gpt-6-sol","messages":[{"role":"user","content":"Hello!"}]}"#)))
    }

    @Test
    func `a request with every field encodes back to the same JSON`() throws {
        let messages =
            #"[{"role":"system","content":"S"},{"role":"user","content":"U"},{"role":"assistant","content":null,"tool_calls":[{"id":"call_1","type":"function","function":{"name":"f","arguments":"{}"}}]},{"role":"tool","content":"42","tool_call_id":"call_1"}]"#
        let tools = #"[{"type":"function","function":{"name":"f","parameters":{"type":"object","properties":{}}}}]"#
        let rest =
            #""tool_choice":{"type":"function","function":{"name":"f"}},"stream":true,"stream_options":{"include_usage":true},"max_completion_tokens":256,"temperature":0.7"#
        let body = #"{"model":"m","messages":"# + messages + #","tools":"# + tools + "," + rest + "}"
        let request = try Completions.Request(bytes: bytes(body))
        #expect(text(request.bytes) == body)

        let expected = Completions.Request(
            model: "m",
            messages: [
                .system("S"),
                .user("U"),
                .assistant(.init(toolCalls: [.init(id: "call_1", name: "f", arguments: "{}")])),
                .tool(.init(id: "call_1", content: "42")),
            ],
            tools: [.init(name: "f", parameters: ["type": "object", "properties": [:]])],
            toolChoice: .function("f"),
            stream: true,
            maxCompletionTokens: 256,
            temperature: 0.7,
            streamOptions: .init(includeUsage: true)
        )
        #expect(request == expected)
        #expect(request.messages.map(\.role) == [.system, .user, .assistant, .tool])
    }
}

extension OpenAI.Chat.Completions.Request.Test.`Edge Case` {
    @Test
    func `a field the types do not know is ignored`() throws {
        let body = #"{"zz_new":1,"model":"m","messages":[{"role":"user","content":"U","zz_new":[]}]}"#
        #expect(try Completions.Request(bytes: bytes(body)) == .init(model: "m", messages: [.user("U")]))
    }

    @Test
    func `a missing field, a field of another type and an unknown role are refused`() {
        #expect(throws: Completions.Decode.Error.missing("model")) {
            try Completions.Request(bytes: bytes(#"{"messages":[]}"#))
        }
        #expect(throws: Completions.Decode.Error.mismatch("model")) {
            try Completions.Request(bytes: bytes(#"{"model":1,"messages":[]}"#))
        }
        #expect(throws: Completions.Decode.Error.mismatch("role")) {
            try Completions.Request(bytes: bytes(#"{"model":"m","messages":[{"role":"narrator","content":"N"}]}"#))
        }
        #expect(throws: Completions.Decode.Error.mismatch("max_completion_tokens")) {
            try Completions.Request(bytes: bytes(#"{"model":"m","messages":[],"max_completion_tokens":-1}"#))
        }
    }
}
