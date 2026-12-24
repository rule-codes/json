public import IETF_RFC_8259

extension JSON {

    public protocol Numeric: Swift.Numeric {

        static var shape: JSON.Shape { get }

        static func parse(events: inout JSON.Span.Stream) throws(JSON.Error) -> Self

        static func parse(number: IETF.RFC.`8259`.Number) throws(JSON.Error) -> Self

        static func value(_ value: Self) -> IETF.RFC.`8259`.Value?
    }
}
