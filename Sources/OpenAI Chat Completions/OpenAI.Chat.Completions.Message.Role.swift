public import IETF_RFC_8259

extension OpenAI.Chat.Completions.Message {
    /// The author of a message.
    public enum Role: String, Sendable, Hashable, CaseIterable {
        case developer
        case system
        case user
        case assistant
        case tool
    }
}

extension OpenAI.Chat.Completions.Message.Role {
    /// Reads a role. A role the reference does not give is refused.
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Chat.Completions.Decode.Error) {
        guard let text = json.string, let role = Self(rawValue: text) else { throw .mismatch("role") }
        self = role
    }

    public var json: IETF.RFC.`8259`.Value { .string(self.rawValue) }
}
