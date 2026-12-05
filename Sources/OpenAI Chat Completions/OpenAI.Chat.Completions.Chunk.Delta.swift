public import IETF_RFC_8259

extension OpenAI.Chat.Completions.Chunk {
    /// What one chunk adds to a choice's message.
    public struct Delta: Sendable, Hashable {
        /// The author, in the choice's first chunk.
        public var role: OpenAI.Chat.Completions.Message.Role?

        /// The next piece of the text.
        public var content: String?

        /// The next pieces of the tool calls.
        public var toolCalls: [OpenAI.Chat.Completions.Tool.Call.Delta]?

        public init(
            role: OpenAI.Chat.Completions.Message.Role? = nil,
            content: String? = nil,
            toolCalls: [OpenAI.Chat.Completions.Tool.Call.Delta]? = nil
        ) {
            self.role = role
            self.content = content
            self.toolCalls = toolCalls
        }
    }
}

extension OpenAI.Chat.Completions.Chunk.Delta {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Chat.Completions.Decode.Error) {
        let fields = try OpenAI.Chat.Completions.Decode.Fields(json, "delta")
        if let value = fields["role"] {
            self.role = try .init(json: value)
        } else {
            self.role = nil
        }
        self.content = try fields.string("content")
        if let array = try fields.array("tool_calls") {
            var deltas: [OpenAI.Chat.Completions.Tool.Call.Delta] = []
            for element in array { deltas.append(try .init(json: element)) }
            self.toolCalls = deltas
        } else {
            self.toolCalls = nil
        }
    }

    /// The delta as a JSON value. A field without a value is left out.
    public var json: IETF.RFC.`8259`.Value {
        var fields: [(key: String, value: IETF.RFC.`8259`.Value)] = []
        if let role { fields.append(("role", role.json)) }
        if let content { fields.append(("content", .string(content))) }
        if let toolCalls { fields.append(("tool_calls", .array(.init(toolCalls.map(\.json))))) }
        return .object(.init(fields))
    }
}
