public import IETF_RFC_3986

extension OpenAI.Chat.Completions {
    /// Where the request goes. Other providers serve this format on another host and path.
    public struct Address: Sendable, Hashable {
        public var host: IETF.RFC.`3986`.URI.Host

        // swift-linter:disable:next raw concept
        // REASON: this is the path of a URL, written with `/` on every platform, not a file system path.
        /// The path of the URL, from its first `/`.
        public var path: String

        // swift-linter:disable:next raw concept
        // REASON: `path` is the path of a URL, written with `/` on every platform, not a file system path.
        public init(host: IETF.RFC.`3986`.URI.Host, path: String) {
            self.host = host
            self.path = path
        }
    }
}

extension OpenAI.Chat.Completions.Address {
    /// OpenAI's own address, as the reference gives it.
    public static let openAI = Self(host: .registeredName("api.openai.com"), path: "/v1/chat/completions")
}
