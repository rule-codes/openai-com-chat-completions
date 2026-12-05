import Byte
import Cardinal
import Ordinal
import IETF_RFC_8259

extension OpenAI.Chat.Completions.Decode {
    /// The members of one JSON object, read by name. A null member reads as an absent one, and a member nobody
    /// asks for is ignored.
    struct Fields {
        let object: IETF.RFC.`8259`.Object

        init(_ value: IETF.RFC.`8259`.Value, _ name: String) throws(OpenAI.Chat.Completions.Decode.Error) {
            guard let object = value.object else { throw .mismatch(name) }
            self.object = object
        }
    }
}

extension OpenAI.Chat.Completions.Decode.Fields {
    subscript(_ key: String) -> IETF.RFC.`8259`.Value? {
        guard let value = object[key], !value.isNull else { return nil }
        return value
    }

    func required(_ key: String) throws(OpenAI.Chat.Completions.Decode.Error) -> IETF.RFC.`8259`.Value {
        guard let value = self[key] else { throw .missing(key) }
        return value
    }

    func string(_ key: String) throws(OpenAI.Chat.Completions.Decode.Error) -> String? {
        guard let value = self[key] else { return nil }
        guard let string = value.string else { throw .mismatch(key) }
        return string
    }

    /// A count: a whole number, zero or more.
    func cardinal(_ key: String) throws(OpenAI.Chat.Completions.Decode.Error) -> Cardinal? {
        guard let value = self[key] else { return nil }
        guard let int = value.number?.int else { throw .mismatch(key) }
        do throws(Cardinal.Error) {
            return try Cardinal(int)
        } catch {
            throw .mismatch(key)
        }
    }

    /// A position from zero.
    func ordinal(_ key: String) throws(OpenAI.Chat.Completions.Decode.Error) -> Ordinal? {
        guard let value = self[key] else { return nil }
        guard let int = value.number?.int else { throw .mismatch(key) }
        do throws(Ordinal.Error) {
            return try Ordinal(int)
        } catch {
            throw .mismatch(key)
        }
    }

    func double(_ key: String) throws(OpenAI.Chat.Completions.Decode.Error) -> Double? {
        guard let value = self[key] else { return nil }
        guard let number = value.number else { throw .mismatch(key) }
        return number.double
    }

    func bool(_ key: String) throws(OpenAI.Chat.Completions.Decode.Error) -> Bool? {
        guard let value = self[key] else { return nil }
        guard let bool = value.bool else { throw .mismatch(key) }
        return bool
    }

    func array(_ key: String) throws(OpenAI.Chat.Completions.Decode.Error) -> IETF.RFC.`8259`.Array? {
        guard let value = self[key] else { return nil }
        guard let array = value.array else { throw .mismatch(key) }
        return array
    }

    /// The value of a required member.
    func the<T>(
        _ key: String,
        _ read: (String) throws(OpenAI.Chat.Completions.Decode.Error) -> T?
    ) throws(OpenAI.Chat.Completions.Decode.Error) -> T {
        guard let value = try read(key) else { throw .missing(key) }
        return value
    }
}

extension OpenAI.Chat.Completions.Decode {
    /// A count as a JSON number, written as its decimal digits.
    static func json(_ count: Cardinal) -> IETF.RFC.`8259`.Value {
        do throws(Cardinal.Error) {
            return .number(.init(try Int(count)))
        } catch {
            let text = count.description
            return .number(.init(UInt64(text) ?? .max, original: .init([Byte](utf8: text))))
        }
    }

    /// A position as a JSON number, written as its decimal digits.
    static func json(_ position: Ordinal) -> IETF.RFC.`8259`.Value {
        guard let int = Int(exactly: position) else {
            let text = position.description
            return .number(.init(UInt64(text) ?? .max, original: .init([Byte](utf8: text))))
        }
        return .number(.init(int))
    }
}
