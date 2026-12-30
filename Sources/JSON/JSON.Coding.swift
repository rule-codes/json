public import Byte
public import Coder
public import IETF_RFC_8259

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

        func shape(in trail: inout JSON.Shape.Trail) -> JSON.Shape

        func json(_ output: borrowing Output) throws(JSON.Error) -> JSON

        func parse(json: JSON) throws(JSON.Error) -> Output
    }
}

extension JSON.Coding {

    @inlinable
    public func omits(_ output: borrowing Output) -> Swift::Bool {
        false
    }

    @inlinable
    public var shape: JSON.Shape { .any }

    @inlinable
    public func shape(in trail: inout JSON.Shape.Trail) -> JSON.Shape { shape }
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

extension JSON.Coding {

    @inlinable
    public func json(_ output: borrowing Output) throws(JSON.Error) -> JSON {
        var text: [UInt8] = []
        try serialize(output, into: &text)
        do throws(IETF.RFC.`8259`.Error) {
            return JSON(
                try text.span.bytes { (bytes: borrowing Swift::Span<Byte>) throws(IETF.RFC.`8259`.Error) in
                    try IETF.RFC.`8259`.Decode.parse(bytes)
                }
            )
        } catch {
            throw JSON.Error(error)
        }
    }

    @inlinable
    public func parse(json: JSON) throws(JSON.Error) -> Output {
        let text = JSON.Encode.encode(json.value)
        return try text.span.bytes { (bytes: borrowing Swift::Span<Byte>) throws(JSON.Error) in
            try parse(bytes)
        }
    }
}

extension JSON.Coding {

    @_disfavoredOverload
    @inlinable
    public func serialize(_ output: borrowing Output) throws(JSON.Error) -> [Byte] {
        var units: Buffer = []
        try serialize(output, into: &units)
        return [Byte](bitPatterns: units)
    }
}
