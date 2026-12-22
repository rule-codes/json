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
    public typealias Buffer = [UInt8]
    public typealias Failure = JSON.Error

    @inlinable
    public var shape: JSON.Shape { Value.shape }

    @inlinable
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Value {
        try Value.parse(events: &input)
    }

    @inlinable
    public func serialize(_ output: borrowing Value, into buffer: inout [UInt8]) throws(JSON.Error) {
        JSON.Encode.encode(try json(output).value, into: &buffer)
    }

    @inlinable
    public func json(_ output: borrowing Value) throws(JSON.Error) -> JSON {
        let value = Value.value(copy output)
        if case .number(let number) = value, case .float(let float) = number.parsed, !float.isFinite {
            throw .typeMismatch(expected: "a finite number", got: number.description)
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

    @inlinable
    public static func value(_ value: Int) -> IETF.RFC.`8259`.Value { JSON.number(value).value }

    @inlinable
    public static func parse(events: inout JSON.Span.Stream) throws(JSON.Error) -> Int {
        guard let token = try events.next() else {
            throw .typeMismatch(expected: "int", got: "end of input")
        }
        guard token == .number else {
            throw .typeMismatch(expected: "int", got: token.description)
        }
        return try parse(number: try events.number())
    }

    @inlinable
    public static func parse(number: IETF.RFC.`8259`.Number) throws(JSON.Error) -> Int {
        guard let int64 = number.int64, let value = Int(exactly: int64) else {
            throw .typeMismatch(expected: "int", got: "number out of range")
        }
        return value
    }
}

extension Int64: JSON.Numeric {

    @inlinable
    public static var shape: JSON.Shape { .integer }

    @inlinable
    public static func value(_ value: Int64) -> IETF.RFC.`8259`.Value {
        .number(IETF.RFC.`8259`.Number(value, original: .init(utf8: Swift::String(value))))
    }

    @inlinable
    public static func parse(events: inout JSON.Span.Stream) throws(JSON.Error) -> Int64 {
        guard let token = try events.next() else {
            throw .typeMismatch(expected: "int64", got: "end of input")
        }
        guard token == .number else {
            throw .typeMismatch(expected: "int64", got: token.description)
        }
        return try parse(number: try events.number())
    }

    @inlinable
    public static func parse(number: IETF.RFC.`8259`.Number) throws(JSON.Error) -> Int64 {
        guard let value = number.int64 else {
            throw .typeMismatch(expected: "int64", got: "number out of range")
        }
        return value
    }
}

extension Double: JSON.Numeric {

    @inlinable
    public static var shape: JSON.Shape { .number }

    @inlinable
    public static func value(_ value: Double) -> IETF.RFC.`8259`.Value { JSON.number(value).value }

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

extension JSON.Number: Swift.Equatable where Value: Swift.Equatable {}
extension JSON.Number: Swift.Hashable where Value: Swift.Hashable {}
