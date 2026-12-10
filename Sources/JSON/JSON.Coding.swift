public import Coder

extension JSON {

    public protocol Coding<Output>: Coder::Coding
    where
        Input == JSON.Span.Stream,
        Buffer == [UInt8],
        Failure == JSON.Error,
        Output: Copyable & Escapable
    {
        func omits(_ output: borrowing Output) -> Swift::Bool

        var shape: JSON.Shape { get }
    }
}

extension JSON.Coding {

    @inlinable
    public func omits(_ output: borrowing Output) -> Swift::Bool {
        false
    }

    @inlinable
    public var shape: JSON.Shape { .any }
}

extension JSON.Coding {

    @inlinable
    public func parse(_ bytes: borrowing Swift.Span<Byte>) throws(JSON.Error) -> Output {
        var events = JSON.Span.Stream(bytes)
        let output = try parse(&events)
        try events.finish()
        return output
    }

    @inlinable
    public func parse(_ text: Swift::String) throws(JSON.Error) -> Output {
        let bytes = text.utf8.map { Byte($0) }
        return try parse(bytes.span)
    }
}
