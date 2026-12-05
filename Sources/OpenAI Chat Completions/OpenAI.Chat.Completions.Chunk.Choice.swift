public import Ordinal
public import IETF_RFC_8259

extension OpenAI.Chat.Completions.Chunk {
    /// The next piece of one of the answers.
    public struct Choice: Sendable, Hashable {
        public var index: Ordinal

        public var delta: Delta

        /// Why the model stopped; absent until the choice's last chunk.
        public var finishReason: OpenAI.Chat.Completions.Finish?

        public init(index: Ordinal, delta: Delta, finishReason: OpenAI.Chat.Completions.Finish? = nil) {
            self.index = index
            self.delta = delta
            self.finishReason = finishReason
        }
    }
}

extension OpenAI.Chat.Completions.Chunk.Choice {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Chat.Completions.Decode.Error) {
        let fields = try OpenAI.Chat.Completions.Decode.Fields(json, "choices")
        self.index = try fields.the("index", fields.ordinal)
        self.delta = try .init(json: fields.required("delta"))
        if let value = fields["finish_reason"] {
            self.finishReason = try .init(json: value)
        } else {
            self.finishReason = nil
        }
    }

    /// The choice as a JSON value. `finish_reason` is always written, as null when there is none.
    public var json: IETF.RFC.`8259`.Value {
        [
            "index": OpenAI.Chat.Completions.Decode.json(index),
            "delta": delta.json,
            "finish_reason": finishReason?.json ?? .null,
        ]
    }
}
