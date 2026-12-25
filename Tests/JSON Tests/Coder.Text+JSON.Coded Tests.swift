import Coder
import JSON
import Testing

@Suite struct `Coder.Text+JSON.Coded Tests` {

    @Test
    func `a number written as text is read, and written as text`() throws {
        #expect(try Coder.Text<Int64>.coder.parse(#""42""#).value == 42)
        #expect(Swift::String(decoding: try Coder.Text<Int64>.coder.serialize(.init(42)), as: UTF8.self) == #""42""#)
    }

    @Test
    func `a text that breaks its format is kept without a value`() throws {
        let text = try Coder.Text<Int64>.coder.parse(#""many""#)
        #expect(text.value == nil)
        #expect(Swift::String(decoding: try Coder.Text<Int64>.coder.serialize(text), as: UTF8.self) == #""many""#)
    }

    @Test
    func `a value that is no text is refused`() {
        #expect(throws: JSON.Error.self) { try Coder.Text<Int64>.coder.parse("42") }
    }
}
