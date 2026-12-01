extension OpenAI.Chat.Completions {
    /// The request header that carries the API key.
    public enum Authorization {}
}

extension OpenAI.Chat.Completions.Authorization {
    /// The header's name.
    public static let header = "Authorization"

    /// The header's value for an API key: `Bearer` and the key.
    public static func bearer(_ key: String) -> String {
        "Bearer \(key)"
    }
}
