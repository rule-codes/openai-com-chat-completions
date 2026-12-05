public import Cardinal
public import IETF_RFC_8259

extension OpenAI.Chat.Completions {
    /// The tokens a request took.
    public struct Usage: Sendable, Hashable {
        public var promptTokens: Cardinal

        public var completionTokens: Cardinal

        public var totalTokens: Cardinal

        public init(promptTokens: Cardinal, completionTokens: Cardinal, totalTokens: Cardinal) {
            self.promptTokens = promptTokens
            self.completionTokens = completionTokens
            self.totalTokens = totalTokens
        }
    }
}

extension OpenAI.Chat.Completions.Usage {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Chat.Completions.Decode.Error) {
        let fields = try OpenAI.Chat.Completions.Decode.Fields(json, "usage")
        self.promptTokens = try fields.the("prompt_tokens", fields.cardinal)
        self.completionTokens = try fields.the("completion_tokens", fields.cardinal)
        self.totalTokens = try fields.the("total_tokens", fields.cardinal)
    }

    public var json: IETF.RFC.`8259`.Value {
        [
            "prompt_tokens": OpenAI.Chat.Completions.Decode.json(promptTokens),
            "completion_tokens": OpenAI.Chat.Completions.Decode.json(completionTokens),
            "total_tokens": OpenAI.Chat.Completions.Decode.json(totalTokens),
        ]
    }
}
