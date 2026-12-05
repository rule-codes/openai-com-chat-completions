import IETF_RFC_8259

extension OpenAI.Chat.Completions {
    /// Reading the wire format.
    public enum Decode {}
}

extension OpenAI.Chat.Completions.Decode {
    /// Reads UTF-8 JSON text into a value.
    static func parse(_ bytes: [UInt8]) throws(Error) -> IETF.RFC.`8259`.Value {
        do throws(IETF.RFC.`8259`.Error) {
            return try IETF.RFC.`8259`.Decode.parse(bytes.map { Byte(bitPattern: $0) })
        } catch {
            throw .json(error)
        }
    }
}
