extension OpenAI.Chat.Completions {
    /// The answer as a stream of server-sent events.
    public enum Stream {}
}

extension OpenAI.Chat.Completions.Stream {
    /// The data of the event that ends the stream.
    public static let done = "[DONE]"
}
