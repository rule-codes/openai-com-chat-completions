extension OpenAI.Chat.Completions.Stream {
    /// The data of one server-sent event of the stream.
    public enum Event: Sendable, Hashable {
        case chunk(OpenAI.Chat.Completions.Chunk)

        /// The stream is over.
        case done
    }
}

extension OpenAI.Chat.Completions.Stream.Event {
    /// Reads the data of one event: the text after `data:` on its line, without the space that follows the colon.
    public init(data: String) throws(OpenAI.Chat.Completions.Decode.Error) {
        self =
            if data == OpenAI.Chat.Completions.Stream.done {
                .done
            } else {
                .chunk(try .init(bytes: Array(data.utf8)))
            }
    }

    /// The event's data.
    public var data: String {
        switch self {
        case .chunk(let chunk): String(decoding: chunk.bytes, as: UTF8.self)

        case .done: OpenAI.Chat.Completions.Stream.done
        }
    }
}
