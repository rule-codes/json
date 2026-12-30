public import ASCII
public import Byte
public import IETF_RFC_8259
public import Lexer

extension JSON.Decode {

    @safe
    @usableFromInline
    package struct Implementation: ~Copyable, ~Escapable {
        @usableFromInline
        package var scanner: Lexer::Lexer.Scanner

        @usableFromInline
        package var depth: Int

        @usableFromInline
        package let limit: Int

        @usableFromInline
        package var scratch: [UInt8]

        @inlinable
        @_lifetime(borrow bytes)
        package init(_ bytes: borrowing Swift.Span<Byte>, depth: Int) {
            self.scanner = Lexer::Lexer.Scanner(bytes)
            self.depth = 0
            self.limit = depth
            self.scratch = []
        }
    }
}

extension JSON.Decode.Implementation {

    @inlinable
    package func position() -> IETF.RFC.`8259`.Position {
        position(at: scanner.position)
    }

    @inlinable
    package func position(at cursor: Text.Position) -> IETF.RFC.`8259`.Position {
        scanner.place(at: cursor)
    }
}

extension JSON.Decode.Implementation {

    @inlinable
    package func peek(as _: ASCII.Code.Type) -> ASCII.Code? {
        guard let byte = scanner.peek(), byte.underlying < 0x80 else { return nil }
        return ASCII.Code(unchecked: byte)
    }

    @inlinable
    package func missing(expected: IETF.RFC.`8259`.Error.Expected) -> IETF.RFC.`8259`.Error {
        if let byte = scanner.peek() {
            return .unexpectedToken(at: self.position(), found: .unknown(byte), expected: expected)
        }
        return .unexpectedEndOfInput(at: self.position(), expected: expected)
    }
}

extension JSON.Decode.Implementation {

    @inlinable
    @_lifetime(self: copy self)
    package mutating func string() throws(IETF.RFC.`8259`.Error) -> Swift::String {
        try _lexString(scanner: &scanner, scratch: &scratch)
    }
}

extension JSON.Decode.Implementation {

    @inlinable
    package var offset: UInt64 { UInt64(scanner.position) }

    @inlinable
    @_lifetime(self: copy self)
    package mutating func skip() throws(IETF.RFC.`8259`.Error) {
        var depth = Cardinal(UInt(clamping: self.depth))
        try IETF.RFC.`8259`.Pull.Tokens.skip(value: &scanner, depth: &depth, limit: Cardinal(UInt(clamping: limit)))
    }

    @inlinable
    @_lifetime(self: copy self)
    package mutating func members() throws(IETF.RFC.`8259`.Error) -> [(key: Swift::String, start: UInt64, end: UInt64)] {
        guard try enter(closer: .rightBrace) else { return [] }
        var members: [(key: Swift::String, start: UInt64, end: UInt64)] = []
        repeat {
            let key = try key()
            let start = offset
            try skip()
            members.append((key: key, start: start, end: offset))
        } while try proceed(closer: .rightBrace)
        return members
    }

    @inlinable
    @_lifetime(self: copy self)
    package mutating func elements() throws(IETF.RFC.`8259`.Error) -> [(start: UInt64, end: UInt64)] {
        guard try enter(closer: .rightBracket) else { return [] }
        var elements: [(start: UInt64, end: UInt64)] = []
        repeat {
            let start = offset
            try skip()
            elements.append((start: start, end: offset))
        } while try proceed(closer: .rightBracket)
        return elements
    }
}

extension JSON.Decode.Implementation {

    @inlinable
    @_lifetime(self: copy self)
    package mutating func enter(closer: ASCII.Code) throws(IETF.RFC.`8259`.Error) -> Swift::Bool {
        IETF.RFC.`8259`.Pull.Tokens.skip(whitespace: &scanner)
        scanner.advance()
        depth += 1
        if depth > limit {
            throw .depthExceeded(at: self.position(), limit: limit)
        }
        IETF.RFC.`8259`.Pull.Tokens.skip(whitespace: &scanner)
        guard let code = self.peek(as: ASCII.Code.self), code == closer else { return true }
        scanner.advance()
        depth -= 1
        return false
    }

    @inlinable
    @_lifetime(self: copy self)
    package mutating func proceed(closer: ASCII.Code) throws(IETF.RFC.`8259`.Error) -> Swift::Bool {
        IETF.RFC.`8259`.Pull.Tokens.skip(whitespace: &scanner)
        guard let code = self.peek(as: ASCII.Code.self) else {
            throw self.missing(expected: closer == .rightBrace ? .objectEnd : .arrayEnd)
        }
        switch code {
        case closer:
            scanner.advance()
            depth -= 1
            return false

        case .comma:
            scanner.advance()
            return true

        default:
            throw .unexpectedToken(at: self.position(), found: .unknown(code.byte), expected: .commaOrEnd)
        }
    }

    @inlinable
    @_lifetime(self: copy self)
    package mutating func key() throws(IETF.RFC.`8259`.Error) -> Swift::String {
        try expect(.quotationMark, .objectKey)
        let key = try self.string()
        try colon()
        return key
    }

    @inlinable
    @_lifetime(self: copy self)
    package mutating func expect(_ code: ASCII.Code, _ expected: IETF.RFC.`8259`.Error.Expected) throws(IETF.RFC.`8259`.Error) {
        IETF.RFC.`8259`.Pull.Tokens.skip(whitespace: &scanner)
        guard let found = self.peek(as: ASCII.Code.self) else {
            throw self.missing(expected: expected)
        }
        guard found == code else {
            throw .unexpectedToken(at: self.position(), found: .unknown(found.byte), expected: expected)
        }
    }

    @inlinable
    @_lifetime(self: copy self)
    package mutating func colon() throws(IETF.RFC.`8259`.Error) {
        try expect(.colon, .colon)
        scanner.advance()
    }
}

extension JSON.Decode.Implementation {

    @inlinable
    package static func first(_ bytes: borrowing Swift.Span<Byte>) -> Byte? {
        var scanner = Lexer::Lexer.Scanner(bytes)
        IETF.RFC.`8259`.Pull.Tokens.skip(whitespace: &scanner)
        return scanner.peek()
    }

    @inlinable
    package static func check(_ bytes: borrowing Swift.Span<Byte>, depth: Int) throws(IETF.RFC.`8259`.Error) {
        var parser = JSON.Decode.Implementation(bytes, depth: depth)
        try parser.skip()
        IETF.RFC.`8259`.Pull.Tokens.skip(whitespace: &parser.scanner)
        if !parser.scanner.isAtEnd {
            throw .trailingContent(at: parser.position())
        }
    }

    @inlinable
    package static func members(
        _ bytes: borrowing Swift.Span<Byte>,
        depth: Int
    ) throws(IETF.RFC.`8259`.Error) -> [(key: Swift::String, start: UInt64, end: UInt64)] {
        var parser = JSON.Decode.Implementation(bytes, depth: depth)
        return try parser.members()
    }

    @inlinable
    package static func elements(
        _ bytes: borrowing Swift.Span<Byte>,
        depth: Int
    ) throws(IETF.RFC.`8259`.Error) -> [(start: UInt64, end: UInt64)] {
        var parser = JSON.Decode.Implementation(bytes, depth: depth)
        return try parser.elements()
    }
}
