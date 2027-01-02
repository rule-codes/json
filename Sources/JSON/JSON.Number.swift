public import Byte
import Coder
public import IETF_RFC_8259

extension JSON {

    @frozen public struct Number<Value: JSON.Numeric> {
        @inlinable
        public init() {}
    }
}

extension JSON.Number: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = Value
    public typealias Buffer = [Byte]
    public typealias Failure = JSON.Error

    @inlinable
    public var shape: JSON.Shape { Value.shape }

    @inlinable
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Value {
        try Value.parse(events: &input)
    }

    @inlinable
    public func serialize(_ output: borrowing Value, into buffer: inout [Byte]) throws(JSON.Error) {
        JSON.Encode.encode(try json(output).value, into: &buffer)
    }

    @inlinable
    public func json(_ output: borrowing Value) throws(JSON.Error) -> JSON {
        guard let value = Value.value(copy output) else {
            throw .typeMismatch(expected: "a finite number", got: "\(copy output)")
        }
        return JSON(value)
    }

    @inlinable
    public func parse(json: JSON) throws(JSON.Error) -> Value {
        guard let number = json.value.number else { throw .typeMismatch(expected: "number", got: json.typeName) }
        return try Value.parse(number: number)
    }
}

extension Int: JSON.Numeric {

    @inlinable
    public static var shape: JSON.Shape { .integer }
}

extension Int32: JSON.Numeric {

    @inlinable
    public static var shape: JSON.Shape { .integer }
}

extension Int64: JSON.Numeric {

    @inlinable
    public static var shape: JSON.Shape { .integer }
}

extension UInt: JSON.Numeric {

    @inlinable
    public static var shape: JSON.Shape { .integer }
}

extension UInt32: JSON.Numeric {

    @inlinable
    public static var shape: JSON.Shape { .integer }
}

extension UInt64: JSON.Numeric {

    @inlinable
    public static var shape: JSON.Shape { .integer }
}

extension Int8: JSON.Numeric {

    @inlinable
    public static var shape: JSON.Shape { .integer }
}

extension Int16: JSON.Numeric {

    @inlinable
    public static var shape: JSON.Shape { .integer }
}

extension Int128: JSON.Numeric {

    @inlinable
    public static var shape: JSON.Shape { .integer }
}

extension UInt8: JSON.Numeric {

    @inlinable
    public static var shape: JSON.Shape { .integer }
}

extension UInt16: JSON.Numeric {

    @inlinable
    public static var shape: JSON.Shape { .integer }
}

extension UInt128: JSON.Numeric {

    @inlinable
    public static var shape: JSON.Shape { .integer }
}

extension JSON.Numeric where Self: Swift.FixedWidthInteger {

    @inlinable
    public static func value(_ value: Self) -> IETF.RFC.`8259`.Value? {
        .number(IETF.RFC.`8259`.Number(value))
    }

    @inlinable
    public static func parse(events: inout JSON.Span.Stream) throws(JSON.Error) -> Self {
        guard let token = try events.next() else {
            throw .typeMismatch(expected: "\(Self.isSigned ? "int" : "uint")\(Self.bitWidth)", got: "end of input")
        }
        guard token == .number else {
            throw .typeMismatch(expected: "\(Self.isSigned ? "int" : "uint")\(Self.bitWidth)", got: token.description)
        }
        return try parse(number: try events.number())
    }

    @inlinable
    public static func parse(number: IETF.RFC.`8259`.Number) throws(JSON.Error) -> Self {
        guard let value = Self(exactly: number) else {
            throw .typeMismatch(
                expected: "\(Self.isSigned ? "int" : "uint")\(Self.bitWidth)",
                got: number.isInteger ? "number out of range" : "a number that is not whole"
            )
        }
        return value
    }
}

extension Double: JSON.Numeric {

    @inlinable
    public static var shape: JSON.Shape { .number }

    @inlinable
    public static func value(_ value: Double) -> IETF.RFC.`8259`.Value? { JSON.number(value)?.value }

    @inlinable
    public static func parse(events: inout JSON.Span.Stream) throws(JSON.Error) -> Double {
        guard let token = try events.next() else {
            throw .typeMismatch(expected: "double", got: "end of input")
        }
        guard token == .number else {
            throw .typeMismatch(expected: "double", got: token.description)
        }
        return try parse(number: try events.number())
    }

    @inlinable
    public static func parse(number: IETF.RFC.`8259`.Number) throws(JSON.Error) -> Double {
        number.double
    }
}

extension Float: JSON.Numeric {

    @inlinable
    public static var shape: JSON.Shape { .number }
}

#if !((os(macOS) || targetEnvironment(macCatalyst)) && arch(x86_64))
    extension Float16: JSON.Numeric {

        @inlinable
        public static var shape: JSON.Shape { .number }
    }
#endif

extension JSON.Numeric where Self: Swift.BinaryFloatingPoint & Swift.LosslessStringConvertible {

    @inlinable
    public static func value(_ value: Self) -> IETF.RFC.`8259`.Value? {
        IETF.RFC.`8259`.Number.Original(utf8: value.description).flatMap(IETF.RFC.`8259`.Number.init).map { .number($0) }
    }

    @inlinable
    public static func parse(events: inout JSON.Span.Stream) throws(JSON.Error) -> Self {
        guard let token = try events.next() else {
            throw .typeMismatch(expected: "float\(MemoryLayout<Self>.size * 8)", got: "end of input")
        }
        guard token == .number else {
            throw .typeMismatch(expected: "float\(MemoryLayout<Self>.size * 8)", got: token.description)
        }
        return try parse(number: try events.number())
    }

    @inlinable
    public static func parse(number: IETF.RFC.`8259`.Number) throws(JSON.Error) -> Self {
        guard let value = Self(number.original.string), value.isFinite else {
            throw .typeMismatch(expected: "float\(MemoryLayout<Self>.size * 8)", got: "number out of range")
        }
        return value
    }
}

extension JSON.Number: JSON.Keying where Value: Swift.FixedWidthInteger {

    @inlinable
    public func name(_ output: borrowing Value) throws(JSON.Error) -> Swift::String {
        Swift::String(copy output)
    }

    @inlinable
    public func parse(name: Swift::String) throws(JSON.Error) -> Value {
        let digits = name.utf8.first == UInt8(ascii: "-") ? name.utf8.dropFirst() : name.utf8[...]
        guard let value = Value(name), let first = digits.first,
            name == "0" || (UInt8(ascii: "1")...UInt8(ascii: "9")).contains(first)
        else {
            throw .typeMismatch(expected: "\(Value.isSigned ? "int" : "uint")\(Value.bitWidth) as the text of a key", got: "\"\(name)\"")
        }
        return value
    }
}

extension JSON.Number: Swift.Equatable where Value: Swift.Equatable {}
extension JSON.Number: Swift.Hashable where Value: Swift.Hashable {}
