public import IETF_RFC_8259

extension OpenAI.Chat.Completions.Decode {
    /// Why a JSON text is not the document it was read as.
    public enum Error: Swift.Error, Sendable, Equatable {
        /// The text is not JSON.
        case json(IETF.RFC.`8259`.Error)

        /// A field the document requires is absent or null.
        case missing(String)

        /// A field, or the document itself, has another JSON type or a value outside the set the reference gives.
        case mismatch(String)
    }
}
