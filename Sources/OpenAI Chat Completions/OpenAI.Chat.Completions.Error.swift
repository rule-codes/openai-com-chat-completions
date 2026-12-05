public import IETF_RFC_8259

extension OpenAI.Chat.Completions {
    /// The body of an answer that is not a success: the object under `error`.
    public struct Error: Swift.Error, Sendable, Hashable {
        /// What went wrong, for a person to read.
        public var message: String

        /// The kind of error, for example `invalid_request_error`.
        public var type: String

        /// The request field the error is about.
        public var param: String?

        /// The error's code, for example `invalid_api_key`.
        public var code: String?

        public init(message: String, type: String, param: String? = nil, code: String? = nil) {
            self.message = message
            self.type = type
            self.param = param
            self.code = code
        }
    }
}

extension OpenAI.Chat.Completions.Error {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Chat.Completions.Decode.Error) {
        let body = try OpenAI.Chat.Completions.Decode.Fields(json, "error")
        let fields = try OpenAI.Chat.Completions.Decode.Fields(body.required("error"), "error")
        self.message = try fields.the("message", fields.string)
        self.type = try fields.the("type", fields.string)
        self.param = try fields.string("param")
        self.code = try fields.string("code")
    }

    public init(bytes: [UInt8]) throws(OpenAI.Chat.Completions.Decode.Error) {
        let json = try OpenAI.Chat.Completions.Decode.parse(bytes)
        try self.init(json: json)
    }

    /// The body as a JSON value. `param` and `code` are always written, as null when there is none.
    public var json: IETF.RFC.`8259`.Value {
        [
            "error": [
                "message": .string(message),
                "type": .string(type),
                "param": param.map { .string($0) } ?? .null,
                "code": code.map { .string($0) } ?? .null,
            ]
        ]
    }

    /// The body as UTF-8 JSON bytes.
    public var bytes: [UInt8] { IETF.RFC.`8259`.Encode.encode(json) }
}
