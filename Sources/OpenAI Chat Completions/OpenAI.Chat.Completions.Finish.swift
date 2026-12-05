public import IETF_RFC_8259

extension OpenAI.Chat.Completions {
    /// Why the model stopped (`finish_reason`). The reference gives the values named here; a value another
    /// provider sends is kept as it came.
    public struct Finish: RawRepresentable, Sendable, Hashable {
        public var rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension OpenAI.Chat.Completions.Finish {
    /// The model reached a natural end or a stop sequence.
    public static let stop = Self(rawValue: "stop")

    /// The token limit was reached.
    public static let length = Self(rawValue: "length")

    /// The model called a tool.
    public static let toolCalls = Self(rawValue: "tool_calls")

    /// A content filter left content out.
    public static let contentFilter = Self(rawValue: "content_filter")

    /// The model called a function, in the older format.
    public static let functionCall = Self(rawValue: "function_call")
}

extension OpenAI.Chat.Completions.Finish {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Chat.Completions.Decode.Error) {
        guard let text = json.string else { throw .mismatch("finish_reason") }
        self.init(rawValue: text)
    }

    public var json: IETF.RFC.`8259`.Value { .string(self.rawValue) }
}
