public import Coder
public import IETF_RFC_8259

extension JSON {

    public enum Format {}
}

extension JSON.Format: Coder::Coder.Format {
    public typealias Input = JSON.Span.Stream
    public typealias Buffer = [UInt8]
    public typealias Failure = JSON.Error
    public typealias Key = Swift::String
    public typealias Reading = JSON.Span.Stream.Place
    public typealias Writing = UInt8

    @inlinable
    public static func reading(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Reading { .first }

    @inlinable
    public static func key(_ reading: inout Reading, from input: inout JSON.Span.Stream) throws(JSON.Error) -> Swift::String? {
        try input.member(at: &reading)
    }

    @inlinable
    public static func name(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Swift::String? {
        guard input.peek() == UInt8(ascii: "\"") else { return nil }
        try input.expect(.string)
        return try input.string()
    }

    @inlinable
    public static func matches(_ key: borrowing Swift::String, _ name: borrowing Coder::Coder.Name) -> Swift::Bool {
        IETF.RFC.`8259`.Object.Name(copy key) == IETF.RFC.`8259`.Object.Name(name.text)
    }

    @inlinable
    public static func skip(_ input: inout JSON.Span.Stream) throws(JSON.Error) { try input.skip() }

    public static func unknown(_ name: Swift::String, at input: borrowing JSON.Span.Stream) -> JSON.Error {
        JSON.Error(.typeMismatch(expected: "one of the cases", got: name), under: nil, at: input.position())
    }

    public static func refused(_ refusal: Coder::Coder.Refusal, at input: borrowing JSON.Span.Stream) -> JSON.Error {
        JSON.Error(JSON.Error(refusal), under: nil, at: input.position())
    }

    public static func missing(_ name: borrowing Coder::Coder.Name, at input: borrowing JSON.Span.Stream) -> JSON.Error {
        JSON.Error(.missingKey(name.text), under: nil, at: input.position())
    }

    public static func failure(_ failure: JSON.Error, under name: borrowing Coder::Coder.Name, at input: borrowing JSON.Span.Stream) -> JSON.Error {
        JSON.Error(failure, under: .member(name.text), at: input.position())
    }

    public static func failure(_ failure: JSON.Error, under name: borrowing Coder::Coder.Name) -> JSON.Error {
        JSON.Error(failure, under: .member(name.text))
    }

    @inlinable
    public static var isCounted: Swift::Bool { false }

    @inlinable
    public static func writing(count: Cardinal, into buffer: inout [UInt8]) throws(JSON.Error) -> UInt8 { UInt8(ascii: "{") }

    @inlinable
    public static func write(_ name: borrowing Coder::Coder.Name, _ writing: inout UInt8, into buffer: inout [UInt8]) throws(JSON.Error) {
        buffer.append(writing)
        writing = UInt8(ascii: ",")
        JSON.Encode.encode(.string(name.text), into: &buffer)
        buffer.append(UInt8(ascii: ":"))
    }

    @inlinable
    public static func write(_ name: borrowing Coder::Coder.Name, into buffer: inout [UInt8]) throws(JSON.Error) {
        JSON.Encode.encode(.string(name.text), into: &buffer)
    }

    @inlinable
    public static func end(_ writing: consuming UInt8, into buffer: inout [UInt8]) throws(JSON.Error) {
        if writing == UInt8(ascii: "{") { buffer.append(writing) }
        buffer.append(UInt8(ascii: "}"))
    }
}
