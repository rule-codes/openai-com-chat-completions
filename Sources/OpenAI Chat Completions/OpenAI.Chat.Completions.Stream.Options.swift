public import IETF_RFC_8259

extension OpenAI.Chat.Completions.Stream {
    /// The request's `stream_options`.
    public struct Options: Sendable, Hashable {
        /// Whether one more chunk, with the usage of the whole request and no choices, comes before the end.
        public var includeUsage: Bool?

        public init(includeUsage: Bool? = nil) {
            self.includeUsage = includeUsage
        }
    }
}

extension OpenAI.Chat.Completions.Stream.Options {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Chat.Completions.Decode.Error) {
        let fields = try OpenAI.Chat.Completions.Decode.Fields(json, "stream_options")
        self.includeUsage = try fields.bool("include_usage")
    }

    public var json: IETF.RFC.`8259`.Value {
        guard let includeUsage else { return .object(.init()) }
        return ["include_usage": .bool(includeUsage)]
    }
}
