import IETF_RFC_8259
import OpenAI_Chat_Completions
import Testing

extension OpenAI.Chat.Completions.Tool.Choice {
    @Suite struct Test {
        @Suite struct Unit {}
    }
}

extension OpenAI.Chat.Completions.Tool.Choice.Test.Unit {
    @Test(arguments: [#""none""#, #""auto""#, #""required""#, #"{"type":"function","function":{"name":"f"}}"#])
    func `every tool choice encodes back to the same JSON`(body: String) throws {
        #expect(try Completions.Tool.Choice(json: json(body)).json == (try json(body)))
    }
}
