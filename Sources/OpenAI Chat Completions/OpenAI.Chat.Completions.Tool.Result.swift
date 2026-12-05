public import IETF_RFC_8259

extension OpenAI.Chat.Completions.Tool {
    /// The result of one tool call: the content of a message with the role `tool`.
    public struct Result: Sendable, Hashable {
        /// The id of the call this answers (`tool_call_id`).
        public var id: String

        public var content: OpenAI.Chat.Completions.Message.Content

        public init(id: String, content: OpenAI.Chat.Completions.Message.Content) {
            self.id = id
            self.content = content
        }
    }
}

extension OpenAI.Chat.Completions.Tool.Result {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Chat.Completions.Decode.Error) {
        let fields = try OpenAI.Chat.Completions.Decode.Fields(json, "message")
        guard try fields.the("role", fields.string) == "tool" else { throw .mismatch("role") }
        self.content = try .init(json: fields.required("content"))
        self.id = try fields.the("tool_call_id", fields.string)
    }

    public var json: IETF.RFC.`8259`.Value {
        ["role": "tool", "content": content.json, "tool_call_id": .string(id)]
    }
}
