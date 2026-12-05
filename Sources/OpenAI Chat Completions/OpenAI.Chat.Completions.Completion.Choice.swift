public import Ordinal
public import IETF_RFC_8259

extension OpenAI.Chat.Completions.Completion {
    /// One of the answers the model gave.
    public struct Choice: Sendable, Hashable {
        public var index: Ordinal

        public var message: OpenAI.Chat.Completions.Message.Assistant

        public var finishReason: OpenAI.Chat.Completions.Finish

        public init(
            index: Ordinal,
            message: OpenAI.Chat.Completions.Message.Assistant,
            finishReason: OpenAI.Chat.Completions.Finish
        ) {
            self.index = index
            self.message = message
            self.finishReason = finishReason
        }
    }
}

extension OpenAI.Chat.Completions.Completion.Choice {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Chat.Completions.Decode.Error) {
        let fields = try OpenAI.Chat.Completions.Decode.Fields(json, "choices")
        self.index = try fields.the("index", fields.ordinal)
        self.message = try .init(json: fields.required("message"))
        self.finishReason = try .init(json: fields.required("finish_reason"))
    }

    public var json: IETF.RFC.`8259`.Value {
        ["index": OpenAI.Chat.Completions.Decode.json(index), "message": message.json, "finish_reason": finishReason.json]
    }
}
