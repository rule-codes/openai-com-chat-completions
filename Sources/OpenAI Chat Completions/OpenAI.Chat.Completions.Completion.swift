public import Cardinal
public import IETF_RFC_8259

extension OpenAI.Chat.Completions {
    /// The answer to a request that does not stream: the object `chat.completion`.
    public struct Completion: Sendable, Hashable {
        public var id: String

        /// When the answer was made, in seconds since the Unix epoch.
        public var created: Cardinal

        public var model: String

        public var choices: [Choice]

        public var usage: Usage?

        public init(id: String, created: Cardinal, model: String, choices: [Choice], usage: Usage? = nil) {
            self.id = id
            self.created = created
            self.model = model
            self.choices = choices
            self.usage = usage
        }
    }
}

extension OpenAI.Chat.Completions.Completion {
    /// The value of the field `object`.
    public static let object = "chat.completion"

    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Chat.Completions.Decode.Error) {
        let fields = try OpenAI.Chat.Completions.Decode.Fields(json, Self.object)
        if let object = try fields.string("object"), object != Self.object { throw .mismatch("object") }
        self.id = try fields.the("id", fields.string)
        self.created = try fields.the("created", fields.cardinal)
        self.model = try fields.the("model", fields.string)
        var choices: [Choice] = []
        for element in try fields.the("choices", fields.array) { choices.append(try .init(json: element)) }
        self.choices = choices
        if let value = fields["usage"] { self.usage = try .init(json: value) } else { self.usage = nil }
    }

    public init(bytes: [UInt8]) throws(OpenAI.Chat.Completions.Decode.Error) {
        let json = try OpenAI.Chat.Completions.Decode.parse(bytes)
        try self.init(json: json)
    }

    public var json: IETF.RFC.`8259`.Value {
        var fields: [(key: String, value: IETF.RFC.`8259`.Value)] = [
            ("id", .string(id)),
            ("object", .string(Self.object)),
            ("created", OpenAI.Chat.Completions.Decode.json(created)),
            ("model", .string(model)),
            ("choices", .array(.init(choices.map(\.json)))),
        ]
        if let usage { fields.append(("usage", usage.json)) }
        return .object(.init(fields))
    }

    /// The answer as UTF-8 JSON bytes.
    public var bytes: [UInt8] { IETF.RFC.`8259`.Encode.encode(json) }
}
