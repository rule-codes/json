import IETF_RFC_8259
import JSON

extension JSON {

    internal struct Encoder {

        internal let node: JSON.Encoder.Node

        internal let codingPath: [any CodingKey]

        internal let form: JSON.Form

        internal let level: UInt8
    }
}

extension JSON.Encoder: Swift.Encoder {

    internal var userInfo: [CodingUserInfoKey: Any] { [:] }

    internal func container<Key: CodingKey>(
        keyedBy type: Key.Type
    ) -> KeyedEncodingContainer<Key> {
        KeyedEncodingContainer(
            JSON.Encoder.Keyed<Key>(members: node.object(), codingPath: codingPath, form: form, level: level)
        )
    }

    internal func unkeyedContainer() -> any UnkeyedEncodingContainer {
        JSON.Encoder.Unkeyed(elements: node.array(), codingPath: codingPath, form: form, level: level)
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
        let text = Swift::String(value)
        guard value.bitWidth > 64, let number = IETF.RFC.`8259`.Number.Original(utf8: text).flatMap(IETF.RFC.`8259`.Number.init)
        else { return .number(IETF.RFC.`8259`.Number(value)) }
        return .number(number)
    }

    internal func floating<T: BinaryFloatingPoint & LosslessStringConvertible>(
        _ value: T
    ) throws(EncodingError) -> IETF.RFC.`8259`.Value {
        var text = Swift::String(value)
        if form == .represented, text.hasSuffix(".0") { text.removeLast(2) }
        guard let number = IETF.RFC.`8259`.Number.Original(utf8: text).flatMap(IETF.RFC.`8259`.Number.init) else {
            throw .invalid(value, .init(codingPath: codingPath, debugDescription: "JSON has no representation for the non-finite number \(value)."))
        }
        return .number(number)
    }
}

extension JSON.Encoder {

    internal func encoded<T: Swift.Encodable>(_ value: T) throws(EncodingError) {
        if let refusal = form.refusal(level: level) {
            throw .invalid(value, .init(codingPath: codingPath, debugDescription: refusal))
        }
        if form == .represented, let represented = value as? any JSON.Represented {
            do throws(JSON.Unwritable) { set(try represented.represented()) } catch {
                switch error {
                case .unrepresentable(let description):
                    throw .invalid(value, .init(codingPath: codingPath, debugDescription: description))

                case .thrown(let error): throw error
                }
            }
            return
        }
        do {
            try value.encode(to: JSON.Encoder(node: node, codingPath: codingPath, form: form, level: level &+ 1))
        } catch let error as EncodingError {
            throw error
        } catch {
            throw .invalid(
                value,
                .init(
                    codingPath: codingPath,
                    debugDescription: "\(T.self) threw an error that was not an EncodingError; it is preserved as the underlying error.",
                    underlyingError: error
                )
            )
        }
    }
}
