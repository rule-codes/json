import IETF_RFC_8259
import JSON
import Testing

@Suite
struct `JSON.Decode.Implementation Tests` {
    private typealias Failure = IETF.RFC.`8259`.Error

    private static func failure(_ text: Swift::String, depth: Int = 2, _ read: (borrowing Span<Byte>, Int) throws(Failure) -> Void) -> Failure? {
        let bytes = [Byte](utf8: text)
        do throws(Failure) {
            try read(bytes.span, depth)
            return nil
        } catch {
            return error
        }
    }

    private static func elements(_ text: Swift::String, depth: Int = 2) -> Failure? {
        failure(text, depth: depth) { (bytes: borrowing Span<Byte>, depth: Int) throws(Failure) in
            _ = try JSON.Decode.Implementation.elements(bytes, depth: depth)
        }
    }

    private static func members(_ text: Swift::String, depth: Int = 2) -> Failure? {
        failure(text, depth: depth) { (bytes: borrowing Span<Byte>, depth: Int) throws(Failure) in
            _ = try JSON.Decode.Implementation.members(bytes, depth: depth)
        }
    }

    @Test(arguments: ["[]", "[ ]", "[1]", "[1,[2]]"])
    func `a list is read up to and with its closing bracket`(text: Swift::String) throws {
        let bytes = [Byte](utf8: text + " ")
        let span = bytes.span
        var parser = JSON.Decode.Implementation(span, depth: 2)
        _ = try parser.elements()
        #expect(parser.offset == UInt64(text.utf8.count))
    }

    @Test
    func `the parts of a list and of an object are given by their places`() throws {
        let list = [Byte](utf8: "[1, 23]")
        #expect(try JSON.Decode.Implementation.elements(list.span, depth: 1).map { [$0.start, $0.end] } == [[1, 2], [3, 6]])
        let object = [Byte](utf8: #"{"a":1}"#)
        let members = try JSON.Decode.Implementation.members(object.span, depth: 1)
        #expect(members.map(\.key) == ["a"])
        #expect(members.map { [$0.start, $0.end] } == [[5, 6]])
    }

    @Test
    func `a part that breaks off or goes wrong is refused with its reason`() {
        let refusals = [
            Self.elements("[1]", depth: 0), Self.elements("[1"), Self.elements("[1 2]"),
            Self.members("{"), Self.members("{1:2}"), Self.members(#"{"a":1"#),
            Self.elements("[1é]"),
        ]
        #expect(
            refusals.map { $0?.description } == [
                "Nesting depth exceeded 0 at line 1, column 2 (byte 1)",
                "Unexpected end of input at line 1, column 3 (byte 2), expected ']'",
                "Unexpected 0x32 at line 1, column 4 (byte 3), expected ',' or end of container",
                "Unexpected end of input at line 1, column 2 (byte 1), expected object key (string)",
                "Unexpected 0x31 at line 1, column 2 (byte 1), expected object key (string)",
                "Unexpected end of input at line 1, column 7 (byte 6), expected '}'",
                "Unexpected 0xc3 at line 1, column 3 (byte 2), expected ']'",
            ]
        )
    }
}
