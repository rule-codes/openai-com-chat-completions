public import IETF_RFC_8259

extension OpenAI.Chat.Completions.Tool {
    /// Which tool the model calls, if any.
    public enum Choice: Sendable, Hashable {
        /// The model calls no tool.
        case none

        /// The model decides.
        case auto

        /// The model calls at least one tool.
        case required

        /// The model calls the function with this name.
        case function(String)
    }
}

extension OpenAI.Chat.Completions.Tool.Choice {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Chat.Completions.Decode.Error) {
        switch json {
        case .string("none"): self = .none

        case .string("auto"): self = .auto

        case .string("required"): self = .required

        case .object:
            let fields = try OpenAI.Chat.Completions.Decode.Fields(json, "tool_choice")
            guard try fields.the("type", fields.string) == "function" else { throw .mismatch("type") }
            let function = try OpenAI.Chat.Completions.Decode.Fields(fields.required("function"), "function")
            self = .function(try function.the("name", function.string))

        default: throw .mismatch("tool_choice")
        }
    }

    public var json: IETF.RFC.`8259`.Value {
        switch self {
        case .none: "none"

        case .auto: "auto"

        case .required: "required"

        case .function(let name): ["type": "function", "function": ["name": .string(name)]]
        }
    }
}
