import IETF_RFC_8259

extension JSON.Span {

    // UNFROZEN: its state is the lexer's; parsing may add state, such as a path
    @safe
    public struct Stream: ~Copyable, ~Escapable {
        @usableFromInline
        internal var inner: Lexer.Pull.Stream<IETF.RFC.`8259`.Pull.Tokens>

        @inlinable
        @_lifetime(borrow bytes)
        public init(_ bytes: borrowing Swift.Span<Byte>, depth: Cardinal = 512) {
            self.inner = Lexer.Pull.Stream<IETF.RFC.`8259`.Pull.Tokens>.init(bytes, limit: Cardinal(UInt(clamping: Int(clamping: depth))))
        }
    }
}

extension JSON.Span {

    @available(*, deprecated, renamed: "JSON.Span.Stream")
    public typealias EventStream = JSON.Span.Stream
}

extension JSON.Span.Stream {

    public typealias Token = IETF.RFC.`8259`.Token.Kind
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
        do throws(IETF.RFC.`8259`.Error) { return try inner.next() } catch { throw JSON.Error(error) }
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
    public func position() -> IETF.RFC.`8259`.Position {
        inner.position(at: inner.position)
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

    @available(*, deprecated, renamed: "init(_:depth:)")
    @inlinable
    @_lifetime(borrow bytes)
    public init(_ bytes: borrowing Swift.Span<Byte>, maxDepth: Cardinal) {
        self.init(bytes, depth: maxDepth)
    }

    @available(*, deprecated, message: "rewrite: .init($0, depth: Cardinal(UInt(clamping: $1)))")
    @_disfavoredOverload
    @inlinable
    @_lifetime(borrow bytes)
    public init(_ bytes: borrowing Swift.Span<Byte>, maxDepth: some BinaryInteger) {
        self.init(bytes, depth: Cardinal(UInt(clamping: maxDepth)))
    }

    @available(*, deprecated, renamed: "string()")
    @inlinable
    @_lifetime(self: copy self)
    public mutating func currentString() throws(JSON.Error) -> Swift::String {
        try string()
    }

    @available(*, deprecated, renamed: "number()")
    @inlinable
    @_lifetime(self: copy self)
    public mutating func currentNumber() throws(JSON.Error) -> IETF.RFC.`8259`.Number {
        try number()
    }

    @available(*, deprecated, renamed: "skip()")
    @inlinable
    @_lifetime(self: copy self)
    public mutating func skipValue() throws(JSON.Error) {
        try skip()
    }

    @available(*, deprecated, renamed: "peek()")
    @inlinable
    @_lifetime(self: copy self)
    public mutating func peekStructural() -> UInt8? {
        peek()
    }

    @available(*, deprecated, message: "rewrite: expect(.objectStart)")
    @inlinable
    @_lifetime(self: copy self)
    public mutating func expectObjectStart() throws(JSON.Error) {
        try expect(.objectStart)
    }

    @available(*, deprecated, message: "rewrite: expect(.arrayStart)")
    @inlinable
    @_lifetime(self: copy self)
    public mutating func expectArrayStart() throws(JSON.Error) {
        try expect(.arrayStart)
    }

    @available(*, deprecated, message: "rewrite: expect(.colon)")
    @inlinable
    @_lifetime(self: copy self)
    public mutating func expectColon() throws(JSON.Error) {
        try expect(.colon)
    }
}
