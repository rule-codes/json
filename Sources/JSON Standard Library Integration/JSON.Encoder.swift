import IETF_RFC_8259
import JSON

extension JSON {

    internal struct Encoder {

        internal let node: JSON.Encoder.Node

        internal let codingPath: [any CodingKey]

    }
}

extension JSON.Encoder: Swift.Encoder {

    internal var userInfo: [CodingUserInfoKey: Any] { [:] }

    internal func container<Key: CodingKey>(
        keyedBy type: Key.Type
    ) -> KeyedEncodingContainer<Key> {
        KeyedEncodingContainer(
            JSON.Encoder.Keyed<Key>(members: node.object(), codingPath: codingPath)
        )
    }

    internal func unkeyedContainer() -> any UnkeyedEncodingContainer {
        JSON.Encoder.Unkeyed(elements: node.array(), codingPath: codingPath)
    }

    internal func singleValueContainer() -> any SingleValueEncodingContainer {
        JSON.Encoder.Single(encoder: self)
    }
}

extension JSON.Encoder {

    internal func set(_ value: IETF.RFC.`8259`.Value) {
        node.state = .value(value)
    }

    internal func integer<T: FixedWidthInteger>(_ value: T) -> IETF.RFC.`8259`.Value {
        if let signed = Int64(exactly: value) {
            return .number(IETF.RFC.`8259`.Number(signed, original: .init(utf8: Swift::String(signed))))
        }
        let unsigned = UInt64(value)
        return .number(IETF.RFC.`8259`.Number(unsigned, original: .init(utf8: Swift::String(unsigned))))
    }

    internal func floating<T: BinaryFloatingPoint & LosslessStringConvertible>(
        _ value: T
    ) throws(EncodingError) -> IETF.RFC.`8259`.Value {
        guard value.isFinite else {
            throw .invalidValue(
                value,
                EncodingError.Context(
                    codingPath: codingPath,
                    debugDescription: "JSON has no representation for the non-finite number \(value)."
                )
            )
        }
        let text = Swift::String(value)
        let number = if let parsed = Double(text) { parsed } else { Double(value) }
        return .number(IETF.RFC.`8259`.Number(number, original: .init(utf8: text)))
    }
}

extension JSON.Encoder {

    internal func encoded<T: Swift.Encodable>(_ value: T) throws(EncodingError) {
        do {
            try value.encode(to: self)
        } catch let error as EncodingError {
            throw error
        } catch {
            throw .invalidValue(
                value,
                EncodingError.Context(
                    codingPath: codingPath,
                    debugDescription:
                        "\(T.self) threw an error that was not an EncodingError; "
                        + "it is preserved as the underlying error.",
                    underlyingError: error
                )
            )
        }
    }
}
