import IETF_RFC_8259

extension JSON.Span {

    // UNFROZEN: its state is the lexer's; parsing may add state, such as a path
    @safe
    public struct Stream: ~Copyable, ~Escapable {
        @usableFromInline
        internal var inner: Lexer.Pull.Stream<IETF.RFC.`8259`.Pull.Tokens>

        @usableFromInline
        internal var open: Int

        @inlinable
        @_lifetime(borrow bytes)
        public init(_ bytes: borrowing Swift.Span<Byte>, depth: Cardinal = 512) {
            self.inner = Lexer.Pull.Stream<IETF.RFC.`8259`.Pull.Tokens>.init(bytes, limit: Cardinal(UInt(clamping: Int(clamping: depth))))
            self.open = 0
        }
    }
}

extension JSON.Span.Stream {

    public typealias Token = IETF.RFC.`8259`.Token.Kind

    @usableFromInline
    internal static var ceiling: Int { 128 }
}

extension JSON.Span.Stream {

    @inlinable
    public var isUnforkedAtPositionZero: Swift::Bool {
        inner.isPristine
    }
}

extension JSON.Span.Stream {
    @inlinable
    @_lifetime(self: copy self)
    public mutating func next() throws(JSON.Error) -> Token? {
        let token: Token?
        do throws(IETF.RFC.`8259`.Error) { token = try inner.next() } catch { throw JSON.Error(error) }
        switch token {
        case .arrayStart, .objectStart:
            guard open < Self.ceiling else { throw .depthExceeded(limit: Self.ceiling) }
            open &+= 1

        case .arrayEnd, .objectEnd:
            open &-= 1

        default:
            break
        }
        return token
    }

    @inlinable
    @_lifetime(self: copy self)
    public mutating func string() throws(JSON.Error) -> Swift::String {
        do throws(IETF.RFC.`8259`.Error) { return try inner.currentString() } catch {
            throw JSON.Error(error)
        }
    }

    @inlinable
    @_lifetime(self: copy self)
    public mutating func number() throws(JSON.Error) -> IETF.RFC.`8259`.Number {
        do throws(IETF.RFC.`8259`.Error) { return try inner.currentNumber() } catch {
            throw JSON.Error(error)
        }
    }

    @inlinable
    @_lifetime(self: copy self)
    public mutating func skip() throws(JSON.Error) {
        do throws(IETF.RFC.`8259`.Error) { try inner.skip() } catch { throw JSON.Error(error) }
    }

    @inlinable
    public var offset: Text.Position { inner.position }

    @inlinable
    public func position() -> IETF.RFC.`8259`.Position {
        inner.scanner.place(at: inner.position)
    }

    @inlinable
    @_lifetime(self: copy self)
    public mutating func peek() -> UInt8? {
        inner.peek().map { $0.underlying }
    }

    @inlinable
    @_lifetime(self: copy self)
    internal mutating func finish() throws(JSON.Error) {
        guard !inner.isConsumed else { return }
        guard inner.peek() == nil else {
            throw JSON.Error(IETF.RFC.`8259`.Error.trailingContent(at: position()))
        }
    }
}

extension JSON.Span.Stream {

    package var depth: Int { open }

    @_lifetime(self: copy self)
    package mutating func text() throws(JSON.Error) -> (bytes: [Byte], start: UInt64) {
        _ = peek()
        let start = offset
        try skip()
        let text = inner.scanner.extract(from: start)
        var bytes: [Byte] = []
        bytes.reserveCapacity(text.count)
        for index in text.indices { bytes.append(text[index]) }
        return (bytes, UInt64(start))
    }

    package func position(at offset: UInt64) -> IETF.RFC.`8259`.Position {
        inner.scanner.place(at: Text.Position(Ordinal(UInt(clamping: offset))))
    }
}

extension JSON.Span.Stream {

    @inlinable
    internal static func startsNumber(_ text: Swift::String) -> Swift::Bool {
        text.utf8.span.bytes { (bytes: borrowing Swift::Span<Byte>) in
            var stream = JSON.Span.Stream(bytes)
            guard let unit = stream.peek() else { return false }
            return unit == UInt8(ascii: "-") || UInt8(ascii: "0")...UInt8(ascii: "9") ~= unit
        }
    }
}

extension JSON.Span.Stream {

    @inlinable
    @_lifetime(self: copy self)
    public mutating func expect(_ expected: Token) throws(JSON.Error) {
        guard let token = try next() else {
            throw .invalidSyntax(
                message: "expected \(expected.description), got end of input",
                location: position().location
            )
        }
        guard token != expected else { return }
        switch expected {
        case .objectStart:
            throw .typeMismatch(expected: "object", got: token.description)

        case .arrayStart:
            throw .typeMismatch(expected: "array", got: token.description)

        default:
            throw .invalidSyntax(
                message: "expected \(expected.description), got \(token.description)",
                location: position().location
            )
        }
    }
}

extension JSON.Span.Stream {

    @inlinable
    @_lifetime(self: copy self)
    public mutating func element(_ index: Ordinal) throws(JSON.Error) -> Swift::Bool {
        if index == .zero {
            try expect(.arrayStart)
            guard peek() == UInt8(ascii: "]") else { return true }
            try expect(.arrayEnd)
            return false
        }
        switch try next() {
        case .comma: return true
        case .arrayEnd: return false
        default: throw .invalidSyntax(message: "expected ',' or ']' in an array", location: position().location)
        }
    }

    @inlinable
    @_lifetime(self: copy self)
    public mutating func key(_ index: Ordinal) throws(JSON.Error) -> Swift::String? {
        var place: Place = index == .zero ? .first : .subsequent
        return try member(at: &place)
    }
}

extension JSON {

    @inlinable
    public init(events: inout JSON.Span.Stream) throws(JSON.Error) {
        self = try JSON.Assemble.from(&events)
    }
}

extension JSON.Span.Stream {

    @inlinable
    @_lifetime(self: copy self)
    public mutating func member(at place: inout Place) throws(JSON.Error) -> Swift::String? {
        if place == .first {
            place = .subsequent
            try expect(.objectStart)
            guard peek() != UInt8(ascii: "}") else {
                try expect(.objectEnd)
                return nil
            }
        } else {
            switch try next() {
            case .comma: break
            case .objectEnd: return nil
            default: throw .invalidSyntax(message: "expected ',' or '}' in an object", location: position().location)
            }
        }
        try expect(.string)
        let key = try string()
        try expect(.colon)
        return key
    }
}
