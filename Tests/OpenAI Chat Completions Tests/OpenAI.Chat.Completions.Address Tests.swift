import OpenAI_Chat_Completions
import IETF_RFC_3986
import Testing

extension OpenAI.Chat.Completions.Address {
    @Suite struct Test {
        @Suite struct Unit {}
    }
}

extension OpenAI.Chat.Completions.Address.Test.Unit {
    @Test
    func `the request goes to POST /v1/chat/completions on api.openai.com with a bearer key`() throws {
        #expect(Completions.method == "POST")
        #expect(Completions.Address.openAI.host == (try IETF.RFC.`3986`.URI.Host("api.openai.com")))
        #expect(Completions.Address.openAI.path == "/v1/chat/completions")
        #expect(Completions.Authorization.header == "Authorization")
        #expect(Completions.Authorization.bearer("sk-123") == "Bearer sk-123")
    }

    @Test
    func `another provider's address is a value`() throws {
        let address = Completions.Address(
            host: try IETF.RFC.`3986`.URI.Host("openrouter.ai"),
            path: "/api/v1/chat/completions"
        )
        #expect(address != .openAI)
        #expect(address.path == "/api/v1/chat/completions")
    }
}
