public import ASCII
import ASCII_Grammar
@_spi(Unsafe) public import Array
import Buffer
public import Buffer_Linear
public import Byte
public import IETF_RFC_8259
public import Index
public import Lexer
public import Memory
public import Memory_Small
public import Storage

@usableFromInline
typealias SmallByteArray = Array<Byte>.Small<24>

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
    package static func parse(
        _ bytes: borrowing Swift.Span<Byte>,
        depth: Int
    ) throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value {
        var parser = JSON.Decode.Implementation(bytes, depth: depth)
        return try parser.parse()
    }

    @inlinable
    @_lifetime(self: copy self)
    package mutating func parse() throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value {
        let value = try self.value()

        IETF.RFC.`8259`.Pull.Tokens.skip(whitespace: &scanner)
        if !scanner.isAtEnd {
            throw .trailingContent(at: self.position())
        }

        return value
    }
}

extension JSON.Decode.Implementation {

    @inlinable
    package func position() -> IETF.RFC.`8259`.Position {
        let pos = scanner.position
        return IETF.RFC.`8259`.Position(offset: pos, location: scanner.location(at: pos))
    }

    @inlinable
    package func position(at cursor: Text.Position) -> IETF.RFC.`8259`.Position {
        IETF.RFC.`8259`.Position(offset: cursor, location: scanner.location(at: cursor))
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
    package mutating func value() throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value {
        IETF.RFC.`8259`.Pull.Tokens.skip(whitespace: &scanner)

        guard let code = self.peek(as: ASCII.Code.self) else {
            throw self.missing(expected: .value)
        }

        switch code {
        case .leftBrace:
            scanner.advance()
            return try self.object()

        case .leftBracket:
            scanner.advance()
            return try self.array()

        case .quotationMark:
            let s = try self.string()
            return .string(s)

        case .n:
            try self.expect(literal: [.n, .u, .l, .l])
            return .null

        case .t:
            try self.expect(literal: [.t, .r, .u, .e])
            return .bool(true)

        case .f:
            try self.expect(literal: [.f, .a, .l, .s, .e])
            return .bool(false)

        case .hyphen,
            .`0`...ASCII.Code.`9`:
            let n = try self.number()
            return .number(n)

        default:
            throw .unexpectedToken(
                at: self.position(),
                found: .unknown(code.byte),
                expected: .value
            )
        }
    }
}

extension JSON.Decode.Implementation {
    @inlinable
    @_lifetime(self: copy self)
    package mutating func array() throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value {
        depth += 1
        if depth > limit {
            throw .depthExceeded(at: self.position(), limit: limit)
        }
        defer { depth -= 1 }

        var elements: [IETF.RFC.`8259`.Value] = []

        elements.reserveCapacity(4)

        IETF.RFC.`8259`.Pull.Tokens.skip(whitespace: &scanner)

        if let code = self.peek(as: ASCII.Code.self), code == .rightBracket {
            scanner.advance()
            return .array(IETF.RFC.`8259`.Array(elements))
        }

        elements.append(try self.value())

        while true {
            IETF.RFC.`8259`.Pull.Tokens.skip(whitespace: &scanner)

            guard let code = self.peek(as: ASCII.Code.self) else {
                throw self.missing(expected: .arrayEnd)
            }
            switch code {
            case .rightBracket:
                scanner.advance()
                return .array(IETF.RFC.`8259`.Array(elements))

            case .comma:
                scanner.advance()
                elements.append(try self.value())

            default:
                throw .unexpectedToken(
                    at: self.position(),
                    found: .unknown(code.byte),
                    expected: .commaOrEnd
                )
            }
        }
    }
}

extension JSON.Decode.Implementation {
    @inlinable
    @_lifetime(self: copy self)
    package mutating func object() throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value {
        depth += 1
        if depth > limit {
            throw .depthExceeded(at: self.position(), limit: limit)
        }
        defer { depth -= 1 }

        var members: [(key: Swift::String, value: IETF.RFC.`8259`.Value)] = []

        IETF.RFC.`8259`.Pull.Tokens.skip(whitespace: &scanner)

        if let code = self.peek(as: ASCII.Code.self), code == .rightBrace {
            scanner.advance()
            return .object(IETF.RFC.`8259`.Object(members))
        }

        members.append(try self.member())

        while true {
            IETF.RFC.`8259`.Pull.Tokens.skip(whitespace: &scanner)

            guard let code = self.peek(as: ASCII.Code.self) else {
                throw self.missing(expected: .objectEnd)
            }
            switch code {
            case .rightBrace:
                scanner.advance()
                return .object(IETF.RFC.`8259`.Object(members))

            case .comma:
                scanner.advance()
                members.append(try self.member())

            default:
                throw .unexpectedToken(
                    at: self.position(),
                    found: .unknown(code.byte),
                    expected: .commaOrEnd
                )
            }
        }
    }

    @inlinable
    @_lifetime(self: copy self)
    package mutating func member() throws(IETF.RFC.`8259`.Error) -> (
        key: Swift::String, value: IETF.RFC.`8259`.Value
    ) {
        IETF.RFC.`8259`.Pull.Tokens.skip(whitespace: &scanner)

        guard let firstCode = self.peek(as: ASCII.Code.self) else {
            throw self.missing(expected: .objectKey)
        }
        guard firstCode == .quotationMark else {
            throw .unexpectedToken(
                at: self.position(),
                found: .unknown(firstCode.byte),
                expected: .objectKey
            )
        }
        let key = try self.string()

        IETF.RFC.`8259`.Pull.Tokens.skip(whitespace: &scanner)
        guard let colonCode = self.peek(as: ASCII.Code.self) else {
            throw self.missing(expected: .colon)
        }
        guard colonCode == .colon else {
            throw .unexpectedToken(
                at: self.position(),
                found: .unknown(colonCode.byte),
                expected: .colon
            )
        }
        scanner.advance()

        let value = try self.value()
        return (key: key, value: value)
    }
}

extension JSON.Decode.Implementation {

    @inlinable
    @_lifetime(self: copy self)
    package mutating func expect(literal expected: [ASCII.Code]) throws(IETF.RFC.`8259`.Error) {
        let startCursor = scanner.position
        for expectedCode in expected {

            guard let code = self.peek(as: ASCII.Code.self) else {
                throw self.missing(expected: .value)
            }
            guard code == expectedCode else {
                throw .unexpectedToken(
                    at: position(at: startCursor),
                    found: .unknown(code.byte),
                    expected: .value
                )
            }
            scanner.advance()
        }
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
    @_lifetime(self: copy self)
    package mutating func number() throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Number {
        let startCursor = scanner.position
        var bytes = SmallByteArray(initialCapacity: Index<Byte>.Count(UInt(24)))

        if let b = self.peek(as: ASCII.Code.self), b == .hyphen {
            bytes.append(scanner.consume())
        }

        guard let firstDigit = self.peek(as: ASCII.Code.self), firstDigit.isDigit else {
            throw .invalidNumber(
                at: position(at: startCursor),
                reason: .missingDigits(context: "integer part")
            )
        }

        if firstDigit == .`0` {
            bytes.append(scanner.consume())

            if let next = self.peek(as: ASCII.Code.self), next.isDigit {
                throw .invalidNumber(
                    at: position(at: startCursor),
                    reason: .leadingZeros
                )
            }
        } else {
            while let code = self.peek(as: ASCII.Code.self), code.isDigit {
                bytes.append(scanner.consume())
            }
        }

        var isFloat = false

        if let b = self.peek(as: ASCII.Code.self), b == .period {
            isFloat = true
            bytes.append(scanner.consume())

            guard let firstFracDigit = self.peek(as: ASCII.Code.self), firstFracDigit.isDigit else {
                throw .invalidNumber(
                    at: position(at: startCursor),
                    reason: .missingDigits(context: "fraction")
                )
            }

            while let code = self.peek(as: ASCII.Code.self), code.isDigit {
                bytes.append(scanner.consume())
            }
        }

        if let e = self.peek(as: ASCII.Code.self), e == .e || e == .E {
            isFloat = true
            bytes.append(scanner.consume())

            if let sign = self.peek(as: ASCII.Code.self), sign == .plusSign || sign == .hyphen {
                bytes.append(scanner.consume())
            }

            guard let firstExpDigit = self.peek(as: ASCII.Code.self), firstExpDigit.isDigit else {
                throw .invalidNumber(
                    at: position(at: startCursor),
                    reason: .missingDigits(context: "exponent")
                )
            }

            while let code = self.peek(as: ASCII.Code.self), code.isDigit {
                bytes.append(scanner.consume())
            }
        }

        let span: Swift.Span<Byte> = bytes.span
        let original = IETF.RFC.`8259`.Number.Original(unchecked: span)

        if isFloat {
            let value: Double
            do throws(ASCII.Decimal.Float.Error) {
                value = try ASCII.Decimal.Float.parse(span)
            } catch {
                throw .invalidNumber(
                    at: position(at: startCursor),
                    reason: .overflow
                )
            }
            guard value.isFinite else {
                throw .invalidNumber(
                    at: position(at: startCursor),
                    reason: .overflow
                )
            }
            return IETF.RFC.`8259`.Number(unchecked: .float(value), original: original)
        } else {

            let numStr = original.string
            if let value = Int64(numStr) {
                return IETF.RFC.`8259`.Number(unchecked: .integer(value), original: original)
            } else if let value = UInt64(numStr) {
                return IETF.RFC.`8259`.Number(unchecked: .unsigned(value), original: original)
            } else if let value = Double(numStr), value.isFinite {
                return IETF.RFC.`8259`.Number(unchecked: .float(value), original: original)
            } else {
                throw .invalidNumber(
                    at: position(at: startCursor),
                    reason: .overflow
                )
            }
        }
    }
}

extension JSON.Decode.Implementation {

    @inlinable
    package var offset: Int { Int(bitPattern: scanner.position) }

    @inlinable
    @_lifetime(self: copy self)
    package mutating func skip() throws(IETF.RFC.`8259`.Error) {
        IETF.RFC.`8259`.Pull.Tokens.skip(whitespace: &scanner)
        guard let code = self.peek(as: ASCII.Code.self) else {
            throw self.missing(expected: .value)
        }
        switch code {
        case .leftBrace:
            guard try enter(closer: .rightBrace) else { return }
            repeat {
                try expect(.quotationMark, .objectKey)
                try skip()
                try colon()
                try skip()
            } while try proceed(closer: .rightBrace)

        case .leftBracket:
            guard try enter(closer: .rightBracket) else { return }
            repeat {
                try skip()
            } while try proceed(closer: .rightBracket)

        case .quotationMark, .hyphen, .`0`...ASCII.Code.`9`, .n, .t, .f:
            var depth = Cardinal(UInt(clamping: self.depth))
            try IETF.RFC.`8259`.Pull.Tokens.skip(value: &scanner, depth: &depth, limit: Cardinal(UInt(clamping: limit)))

        default:
            throw .unexpectedToken(at: self.position(), found: .unknown(code.byte), expected: .value)
        }
    }

    @inlinable
    @_lifetime(self: copy self)
    package mutating func members(offsetBy base: Int) throws(IETF.RFC.`8259`.Error) -> [(key: Swift::String, range: Range<Int>)] {
        var members: [(key: Swift::String, range: Range<Int>)] = []
        guard try enter(closer: .rightBrace) else { return members }
        repeat {
            let key = try key()
            IETF.RFC.`8259`.Pull.Tokens.skip(whitespace: &scanner)
            let start = offset
            try skip()
            members.append((key: key, range: (base + start)..<(base + offset)))
        } while try proceed(closer: .rightBrace)
        return members
    }

    @inlinable
    @_lifetime(self: copy self)
    package mutating func elements(offsetBy base: Int) throws(IETF.RFC.`8259`.Error) -> [Range<Int>] {
        var elements: [Range<Int>] = []
        guard try enter(closer: .rightBracket) else { return elements }
        repeat {
            IETF.RFC.`8259`.Pull.Tokens.skip(whitespace: &scanner)
            let start = offset
            try skip()
            elements.append((base + start)..<(base + offset))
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
        depth: Int,
        offsetBy base: Int
    ) throws(IETF.RFC.`8259`.Error) -> [(key: Swift::String, range: Range<Int>)] {
        var parser = JSON.Decode.Implementation(bytes, depth: depth)
        return try parser.members(offsetBy: base)
    }

    @inlinable
    package static func elements(
        _ bytes: borrowing Swift.Span<Byte>,
        depth: Int,
        offsetBy base: Int
    ) throws(IETF.RFC.`8259`.Error) -> [Range<Int>] {
        var parser = JSON.Decode.Implementation(bytes, depth: depth)
        return try parser.elements(offsetBy: base)
    }
}
