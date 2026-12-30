#if Decimal
    public import Byte
    import Coder
    import IETF_RFC_8259
    public import JSON

    extension JSON.Decimal {

        @frozen public struct Coder: Hashable {
            public init() {}
        }
    }

    extension JSON.Decimal: JSON.Coded {

        public static var coder: JSON.Decimal.Coder { JSON.Decimal.Coder() }
    }

    extension JSON.Decimal.Coder: JSON.Coding {
        public typealias Input = JSON.Span.Stream
        public typealias Output = JSON.Decimal
        public typealias Buffer = [Byte]
        public typealias Failure = JSON.Error

        public var shape: JSON.Shape { .number }

        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> JSON.Decimal {
            guard let token = try input.next() else { throw .typeMismatch(expected: "number", got: "end of input") }
            guard token == .number else { throw .typeMismatch(expected: "number", got: token.description) }
            return JSON.Decimal(unchecked: try input.number().original.string)
        }

        public func serialize(_ output: borrowing JSON.Decimal, into buffer: inout [Byte]) throws(JSON.Error) {
            buffer.append(utf8: output.text)
        }

        public func json(_ output: borrowing JSON.Decimal) throws(JSON.Error) -> JSON {
            guard let number = IETF.RFC.`8259`.Number.Original(utf8: output.text).flatMap(IETF.RFC.`8259`.Number.init) else {
                throw .typeMismatch(expected: "a number JSON can hold", got: output.text)
            }
            return JSON(.number(number))
        }

        public func parse(json: JSON) throws(JSON.Error) -> JSON.Decimal {
            guard let number = json.value.number else { throw .typeMismatch(expected: "number", got: json.typeName) }
            return JSON.Decimal(unchecked: number.original.string)
        }
    }
#endif
