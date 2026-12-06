public import IETF_RFC_8259
public import Ordinal

extension OpenAI.Chat.Completions.Tool.Call {
    /// A piece of one tool call in a streamed chunk.
    public struct Delta: Sendable, Hashable {
        /// Which call of the choice this is a piece of.
        public var index: Ordinal

        public var id: String?

        public var name: String?

        /// The next piece of the arguments' text.
        public var arguments: String?

        public init(index: Ordinal, id: String? = nil, name: String? = nil, arguments: String? = nil) {
            self.index = index
            self.id = id
            self.name = name
            self.arguments = arguments
        }
    }
}

extension OpenAI.Chat.Completions.Tool.Call.Delta {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Chat.Completions.Decode.Error) {
        let fields = try OpenAI.Chat.Completions.Decode.Fields(json, "tool_calls")
        self.index = try fields.the("index", fields.ordinal)
        self.id = try fields.string("id")
        if let value = fields["function"] {
            let function = try OpenAI.Chat.Completions.Decode.Fields(value, "function")
            self.name = try function.string("name")
            self.arguments = try function.string("arguments")
        } else {
            self.name = nil
            self.arguments = nil
        }
    }

    /// The delta as a JSON value. `type` is written with the id, as the first delta of a call has both.
    public var json: IETF.RFC.`8259`.Value {
        var fields: [(key: String, value: IETF.RFC.`8259`.Value)] = [("index", OpenAI.Chat.Completions.Decode.json(index))]
        if let id {
            fields.append(("id", .string(id)))
            fields.append(("type", "function"))
        }
        var function: [(key: String, value: IETF.RFC.`8259`.Value)] = []
        if let name { function.append(("name", .string(name))) }
        if let arguments { function.append(("arguments", .string(arguments))) }
        if !function.isEmpty { fields.append(("function", .object(.init(function)))) }
        return .object(.init(fields))
    }
}
