public import Cardinal
public import IETF_RFC_8259

extension OpenAI.Chat.Completions {
    /// The body of `POST /v1/chat/completions`.
    public struct Request: Sendable, Hashable {
        /// The model's id.
        public var model: String

        /// The conversation so far.
        public var messages: [Message]

        /// The functions the model may call.
        public var tools: [Tool]?

        public var toolChoice: Tool.Choice?

        /// Whether the answer comes as a stream of chunks.
        public var stream: Bool?

        public var streamOptions: OpenAI.Chat.Completions.Stream.Options?

        /// The most tokens the answer may take, reasoning tokens included.
        public var maxCompletionTokens: Cardinal?

        /// The sampling temperature, from 0 to 2.
        public var temperature: Double?

        public init(
            model: String,
            messages: [Message],
            tools: [Tool]? = nil,
            toolChoice: Tool.Choice? = nil,
            stream: Bool? = nil,
            maxCompletionTokens: Cardinal? = nil,
            temperature: Double? = nil,
            streamOptions: OpenAI.Chat.Completions.Stream.Options? = nil
        ) {
            self.model = model
            self.messages = messages
            self.tools = tools
            self.toolChoice = toolChoice
            self.stream = stream
            self.streamOptions = streamOptions
            self.maxCompletionTokens = maxCompletionTokens
            self.temperature = temperature
        }
    }
}

extension OpenAI.Chat.Completions.Request {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Chat.Completions.Decode.Error) {
        let fields = try OpenAI.Chat.Completions.Decode.Fields(json, "request")
        self.model = try fields.the("model", fields.string)
        var messages: [OpenAI.Chat.Completions.Message] = []
        for element in try fields.the("messages", fields.array) { messages.append(try .init(json: element)) }
        self.messages = messages
        if let array = try fields.array("tools") {
            var tools: [OpenAI.Chat.Completions.Tool] = []
            for element in array { tools.append(try .init(json: element)) }
            self.tools = tools
        } else {
            self.tools = nil
        }
        if let value = fields["tool_choice"] {
            self.toolChoice = try .init(json: value)
        } else {
            self.toolChoice = nil
        }
        self.stream = try fields.bool("stream")
        if let value = fields["stream_options"] {
            self.streamOptions = try .init(json: value)
        } else {
            self.streamOptions = nil
        }
        self.maxCompletionTokens = try fields.cardinal("max_completion_tokens")
        self.temperature = try fields.double("temperature")
    }

    public init(bytes: [UInt8]) throws(OpenAI.Chat.Completions.Decode.Error) {
        let json = try OpenAI.Chat.Completions.Decode.parse(bytes)
        try self.init(json: json)
    }

    /// The body as a JSON value. A field without a value is left out.
    public var json: IETF.RFC.`8259`.Value {
        var fields: [(key: String, value: IETF.RFC.`8259`.Value)] = [
            ("model", .string(model)),
            ("messages", .array(.init(messages.map(\.json)))),
        ]
        if let tools { fields.append(("tools", .array(.init(tools.map(\.json))))) }
        if let toolChoice { fields.append(("tool_choice", toolChoice.json)) }
        if let stream { fields.append(("stream", .bool(stream))) }
        if let streamOptions { fields.append(("stream_options", streamOptions.json)) }
        if let maxCompletionTokens { fields.append(("max_completion_tokens", OpenAI.Chat.Completions.Decode.json(maxCompletionTokens))) }
        if let temperature { fields.append(("temperature", .number(.init(temperature)))) }
        return .object(.init(fields))
    }

    /// The body as UTF-8 JSON bytes.
    public var bytes: [UInt8] { IETF.RFC.`8259`.Encode.encode(json) }
}
