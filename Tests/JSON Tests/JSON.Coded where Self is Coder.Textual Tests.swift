import Coder
import JSON
import Testing

private struct Letter: Coder::Coder.Textual, JSON.Coded, Equatable {
    let character: Character

    init(coded text: String) throws(Coder::Coder.Refusal) {
        guard let character = text.first, text.count == 1 else { throw Coder::Coder.Refusal(expected: "letter", text: text) }
        self.character = character
    }

    var coded: String { String(character) }
}

@Suite struct `JSON.Coded where Self is Coder.Textual Tests` {

    @Test func `a value whose coded form is its text is a JSON string`() throws {
        let letter = try Letter.coder.parse(#""é""#)
        #expect(letter == (try Letter(coded: "é")))
        #expect(String(decoding: try Letter.coder.serialize(letter), as: UTF8.self) == #""é""#)
        #expect(Letter.shape == .string)
    }

    @Test func `a refused text is a mismatch in the words of the refusal`() {
        #expect(throws: JSON.Error.typeMismatch(expected: "letter", got: #""ab""#)) { try Letter.deserialize(.string("ab")) }
    }
}
