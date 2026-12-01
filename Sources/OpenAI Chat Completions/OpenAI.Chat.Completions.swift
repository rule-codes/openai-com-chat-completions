extension OpenAI.Chat {
    /// The Chat Completions wire format: the request of `POST /v1/chat/completions`, its answer, its streamed
    /// chunks and its error body.
    public enum Completions {}
}

extension OpenAI.Chat.Completions {
    /// The method of the request.
    public static let method = "POST"
}
