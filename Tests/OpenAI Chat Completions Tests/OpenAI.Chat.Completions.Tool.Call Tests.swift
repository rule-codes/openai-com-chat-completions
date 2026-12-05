import OpenAI_Chat_Completions
import IETF_RFC_8259
import Testing

extension OpenAI.Chat.Completions.Tool.Call {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension OpenAI.Chat.Completions.Tool.Call.Test.Unit {
    @Test
    func `tool-call deltas of one call join to the whole call`() throws {
        let stream = [
            #"{"id":"chatcmpl-1","object":"chat.completion.chunk","created":1,"model":"m","choices":[{"index":0,"delta":{"role":"assistant","content":null,"tool_calls":[{"index":0,"id":"call_abc123","type":"function","function":{"name":"get_current_weather","arguments":""}}]},"finish_reason":null}]}"#,
            #"{"id":"chatcmpl-1","object":"chat.completion.chunk","created":1,"model":"m","choices":[{"index":0,"delta":{"tool_calls":[{"index":0,"function":{"arguments":"{\"location\":"}}]},"finish_reason":null}]}"#,
            #"{"id":"chatcmpl-1","object":"chat.completion.chunk","created":1,"model":"m","choices":[{"index":0,"delta":{"tool_calls":[{"index":1,"id":"call_def456","type":"function","function":{"name":"get_time","arguments":"{}"}}]},"finish_reason":null}]}"#,
            #"{"id":"chatcmpl-1","object":"chat.completion.chunk","created":1,"model":"m","choices":[{"index":0,"delta":{"tool_calls":[{"index":0,"function":{"arguments":" \"Boston, MA\"}"}}]},"finish_reason":null}]}"#,
            #"{"id":"chatcmpl-1","object":"chat.completion.chunk","created":1,"model":"m","choices":[{"index":0,"delta":{},"finish_reason":"tool_calls"}]}"#,
        ]
        var deltas: [Completions.Tool.Call.Delta] = []
        for data in stream {
            let chunk = try Completions.Chunk(bytes: bytes(data))
            deltas += chunk.choices.first?.delta.toolCalls ?? []
        }
        #expect(deltas.count == 4)
        let expected: [Completions.Tool.Call] = [
            .init(id: "call_abc123", name: "get_current_weather", arguments: #"{"location": "Boston, MA"}"#),
            .init(id: "call_def456", name: "get_time", arguments: "{}"),
        ]
        #expect(try Completions.Tool.Call.join(deltas) == expected)
    }

    @Test
    func `a whole call cut at any point into deltas joins back to itself`() throws {
        let call = Completions.Tool.Call(id: "call_1", name: "lookup", arguments: #"{"q":"søk 🔎","n":3}"#)
        let arguments = Array(call.arguments)
        for cut in arguments.indices + [arguments.endIndex] {
            let deltas: [Completions.Tool.Call.Delta] = [
                .init(index: 0, id: call.id, name: call.name, arguments: String(arguments[..<cut])),
                .init(index: 0, arguments: String(arguments[cut...])),
            ]
            #expect(try Completions.Tool.Call.join(deltas) == [call])
        }
    }
}

extension OpenAI.Chat.Completions.Tool.Call.Test.`Edge Case` {
    @Test
    func `a call whose deltas carry no id or no name does not join`() throws {
        #expect(throws: Completions.Decode.Error.missing("id")) {
            try Completions.Tool.Call.join([.init(index: 0, name: "f", arguments: "{}")])
        }
        #expect(throws: Completions.Decode.Error.missing("name")) {
            try Completions.Tool.Call.join([.init(index: 0, id: "call_1", arguments: "{}")])
        }
        #expect(try Completions.Tool.Call.join([]) == [])
    }
}
