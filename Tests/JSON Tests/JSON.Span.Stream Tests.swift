import JSON
import Lexer
import Standard_Library_Extensions_Test_Support
import Testing

@Suite
struct `JSON.Span.Stream Tests` {
    static func placed(_ text: String, at offset: UInt) -> String {
        let bytes: [Byte] = Array(text.utf8).map { Byte($0) }
        let span = bytes.span
        let scanner = Lexer::Lexer.Scanner(span)
        return scanner.place(at: Text.Position(Ordinal(offset))).description
    }

    #if os(macOS) || os(Linux) || os(Windows)
        @Test(.hang)
        func `a position is placed up to the end of the text, and one past it stops`() async {
            #expect(Self.placed("[\n1", at: 3) == "line 2, column 2 (byte 3)")
            await #expect(processExitsWith: .failure) {
                _ = `JSON.Span.Stream Tests`.placed("[\n1", at: 4)
            }
        }
    #endif

    @Test
    func `an array walked one element at a time gives each element as the whole document has it`() throws {
        let text = #"[{"name": "a", "lines": [1, 2]}, {"name": "b"}, 3, "four"]"#
        let whole = try JSON.parse(text)
        let bytes: [Byte] = Array(text.utf8).map { Byte($0) }
        var elements: [JSON] = []
        let span = bytes.span
        var events = JSON.Span.Stream(span)
        try events.expect(.arrayStart)
        elements.append(try JSON(events: &events))
        while let token = try events.next(), token != .arrayEnd {
            elements.append(try JSON(events: &events))
        }
        #expect(elements == whole.array)
    }

    @Test
    func `the offset around a skipped value cuts that value out of the text`() throws {
        let bytes: [Byte] = Array(#"{"a": [1, [2]], "b": 3}"#.utf8).map { Byte($0) }
        let span = bytes.span
        var events = JSON.Span.Stream(span)
        try events.expect(.objectStart)
        try events.expect(.string)
        _ = try events.string()
        try events.expect(.colon)
        #expect(events.peek() == UInt8(ascii: "["))
        #expect(events.offset == events.position().offset)
        let start = Int(bitPattern: events.offset)
        try events.skip()
        #expect(Array(bytes[start..<Int(bitPattern: events.offset)]) == Array("[1, [2]]".utf8).map { Byte($0) })
    }

    static func walked(_ text: String) throws -> [String: [JSON]] {
        let bytes: [Byte] = Array(text.utf8).map { Byte($0) }
        let span = bytes.span
        var events = JSON.Span.Stream(span)
        var members: [String: [JSON]] = [:]
        var place: Ordinal = .zero
        while let key = try events.key(place) {
            var elements: [JSON] = []
            while try events.element(Ordinal(UInt(elements.count))) { elements.append(try JSON(events: &events)) }
            members[key] = elements
            try place += .one
        }
        #expect(try events.next() == nil)
        return members
    }

    @Test
    func `the keys of an object and the elements of its arrays are walked, empty ones too`() throws {
        #expect(try Self.walked("{}") == [:])
        #expect(try Self.walked(#"{"a": [1, {"b": 2}], "c": []}"#) == ["a": [1, ["b": 2]], "c": []])
    }

    @Test(arguments: [#"{"a": [1 2]}"#, #"{"a": [1,]}"#, #"{"a": [1] "b": [2]}"#, #"{"a": [1],}"#, #"{"a" [1]}"#, #"{"a": [1"#, "[]"])
    func `a walk refuses text that is not well formed`(_ text: String) {
        #expect(throws: JSON.Error.self) { try Self.walked(text) }
    }
}
