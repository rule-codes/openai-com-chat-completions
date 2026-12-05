import OpenAI_Chat_Completions
import IETF_RFC_8259
import Testing

extension OpenAI.Chat.Completions.Error {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension OpenAI.Chat.Completions.Error.Test.Unit {
    @Test
    func `an error body holds the message, the type, the parameter and the code`() throws {
        let body =
            #"{"error":{"message":"Incorrect API key provided.","type":"invalid_request_error","param":null,"code":"invalid_api_key"}}"#
        let error = try Completions.Error(bytes: bytes(body))
        let expected = Completions.Error(
            message: "Incorrect API key provided.",
            type: "invalid_request_error",
            code: "invalid_api_key"
        )
        #expect(error == expected)
        #expect(text(error.bytes) == body)
    }
}

extension OpenAI.Chat.Completions.Error.Test.`Edge Case` {
    @Test
    func `a field the types do not know is ignored`() throws {
        let body = #"{"error":{"message":"M","type":"T","zz_new":1},"zz_new":1}"#
        #expect(try Completions.Error(bytes: bytes(body)) == .init(message: "M", type: "T"))
    }
}
