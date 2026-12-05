public import IETF_RFC_8259

extension OpenAI.Chat.Completions.Message.Content {
    /// One part of a message's content.
    public enum Part: Sendable, Hashable {
        case text(String)

        /// An image, by its URL or as a `data:` URL.
        case image(url: String)
    }
}

extension OpenAI.Chat.Completions.Message.Content.Part {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Chat.Completions.Decode.Error) {
        let fields = try OpenAI.Chat.Completions.Decode.Fields(json, "content")
        switch try fields.the("type", fields.string) {
        case "text": self = .text(try fields.the("text", fields.string))

        case "image_url":
            let image = try OpenAI.Chat.Completions.Decode.Fields(fields.required("image_url"), "image_url")
            self = .image(url: try image.the("url", image.string))

        default: throw .mismatch("type")
        }
    }

    public var json: IETF.RFC.`8259`.Value {
        switch self {
        case .text(let text): ["type": "text", "text": .string(text)]

        case .image(let url): ["type": "image_url", "image_url": ["url": .string(url)]]
        }
    }
}
