public import IETF_RFC_8259

extension OpenAI.Chat.Completions {
    /// A function the model may call.
    public struct Tool: Sendable, Hashable {
        public var name: String

        /// What the function does; the model reads it to decide when to call.
        public var description: String?

        /// The function's parameters, as a JSON Schema object.
        public var parameters: IETF.RFC.`8259`.Value?

        public init(name: String, description: String? = nil, parameters: IETF.RFC.`8259`.Value? = nil) {
            self.name = name
            self.description = description
            self.parameters = parameters
        }
    }
}

extension OpenAI.Chat.Completions.Tool {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Chat.Completions.Decode.Error) {
        let fields = try OpenAI.Chat.Completions.Decode.Fields(json, "tools")
        guard try fields.the("type", fields.string) == "function" else { throw .mismatch("type") }
        let function = try OpenAI.Chat.Completions.Decode.Fields(fields.required("function"), "function")
        self.name = try function.the("name", function.string)
        self.description = try function.string("description")
        self.parameters = function["parameters"]
    }

    public var json: IETF.RFC.`8259`.Value {
        var function: [(key: String, value: IETF.RFC.`8259`.Value)] = [("name", .string(name))]
        if let description { function.append(("description", .string(description))) }
        if let parameters { function.append(("parameters", parameters)) }
        return ["type": "function", "function": .object(.init(function))]
    }
}
