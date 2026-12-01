import RFC_8259

extension JSON {

    public enum Span {}
}

extension JSON.Span {

    @safe
    public struct EventStream: ~Copyable, ~Escapable {
        @usableFromInline
        internal var inner: Lexer.Pull.Stream<IETF.RFC.`8259`.Pull.Tokens>

        @inlinable
        @_lifetime(borrow bytes)
        public init(_ bytes: borrowing Swift.Span<Byte>, maxDepth: Int = 512) {
            self.inner = Lexer.Pull.Stream<IETF.RFC.`8259`.Pull.Tokens>(bytes, limit: maxDepth)
        }
    }
}

extension JSON.Span.EventStream {

    public typealias Token = IETF.RFC.`8259`.Token.Kind
}

extension JSON.Span.EventStream {

    @inlinable
    public var isUnforkedAtPositionZero: Bool {
        inner.isPristine
    }
}

extension JSON.Span.EventStream {
    @inlinable
    @_lifetime(self: copy self)
    public mutating func next() throws(JSON.Error) -> Token? {
        do throws(IETF.RFC.`8259`.Error) { return try inner.next() } catch { throw JSON.Error(error) }
    }

    @inlinable
    @_lifetime(self: copy self)
    public mutating func currentString() throws(JSON.Error) -> String {
        do throws(IETF.RFC.`8259`.Error) { return try inner.currentString() } catch {
            throw JSON.Error(error)
        }
    }

    @inlinable
    @_lifetime(self: copy self)
    public mutating func currentNumber() throws(JSON.Error) -> IETF.RFC.`8259`.Number {
        do throws(IETF.RFC.`8259`.Error) { return try inner.currentNumber() } catch {
            throw JSON.Error(error)
        }
    }

    @inlinable
    @_lifetime(self: copy self)
    public mutating func skipValue() throws(JSON.Error) {
        do throws(IETF.RFC.`8259`.Error) { try inner.skip() } catch { throw JSON.Error(error) }
    }

    @inlinable
    public func position() -> IETF.RFC.`8259`.Position {
        inner.position(at: inner.position)
    }

    @inlinable
    @_lifetime(self: copy self)
    public mutating func peekStructural() -> UInt8? {
        inner.peek().map(\.underlying)
    }

    /// Ends the read: throws when anything but whitespace follows the value already read (RFC 8259 §2: one value per text).
    @inlinable
    @_lifetime(self: copy self)
    internal mutating func finish() throws(JSON.Error) {
        guard !inner.isConsumed else { return }
        guard inner.peek() == nil else {
            throw JSON.Error(IETF.RFC.`8259`.Error.trailingContent(at: position()))
        }
    }
}

extension JSON.Span.EventStream {
    @inlinable
    @_lifetime(self: copy self)
    public mutating func expectObjectStart() throws(JSON.Error) {
        guard let token = try next() else {
            throw .invalidSyntax(
                message: "expected '{', got end of input",
                location: position().location
            )
        }
        guard token == .objectStart else {
            throw .typeMismatch(expected: "object", got: token.description)
        }
    }

    @inlinable
    @_lifetime(self: copy self)
    public mutating func expectArrayStart() throws(JSON.Error) {
        guard let token = try next() else {
            throw .invalidSyntax(
                message: "expected '[', got end of input",
                location: position().location
            )
        }
        guard token == .arrayStart else {
            throw .typeMismatch(expected: "array", got: token.description)
        }
    }

    @inlinable
    @_lifetime(self: copy self)
    public mutating func expectColon() throws(JSON.Error) {
        guard let token = try next() else {
            throw .invalidSyntax(
                message: "expected ':', got end of input",
                location: position().location
            )
        }
        guard token == .colon else {
            throw .invalidSyntax(
                message: "expected ':', got \(token.description)",
                location: position().location
            )
        }
    }
}
