import IETF_RFC_8259
public import JSON

extension JSON {

    internal struct Decoder {

        internal let source: Source

        internal let codingPath: [any CodingKey]

        internal let form: JSON.Form
    }
}

extension JSON.Decoder: Swift.Decoder {

    internal var userInfo: [CodingUserInfoKey: Any] { [:] }

    internal func container<Key: CodingKey>(
        keyedBy type: Key.Type
    ) throws(DecodingError) -> KeyedDecodingContainer<Key> {
        guard let members = try members() else {
            throw form == .represented ? mismatch([Swift::String: Any].self) : mismatch(KeyedDecodingContainer<Key>.self)
        }
        return KeyedDecodingContainer(JSON.Decoder.Keyed<Key>(members: members, in: self))
    }

    internal func unkeyedContainer() throws(DecodingError) -> any UnkeyedDecodingContainer {
        guard let elements = try elements() else {
            throw form == .represented ? mismatch([Any].self) : mismatch((any UnkeyedDecodingContainer).self)
        }
        return JSON.Decoder.Unkeyed(count: elements.count, codingPath: codingPath, form: form, rest: elements[...])
    }

    internal func singleValueContainer() throws(DecodingError) -> any SingleValueDecodingContainer {
        JSON.Decoder.Single(decoder: self)
    }
}

extension JSON.Decoder {

    internal func members() throws(DecodingError) -> [(key: Swift::String, source: Source)]? {
        switch source {
        case .value(.object(let object)):
            return object.map { (key: $0.key, source: .value($0.value)) }

        case .text(let document):
            return try text { () throws(IETF.RFC.`8259`.Error) in try document.members() }

        case .value:
            return nil
        }
    }

    internal func elements() throws(DecodingError) -> [Source]? {
        switch source {
        case .value(.array(let array)):
            return array.map(Source.value)

        case .text(let document):
            return try text { () throws(IETF.RFC.`8259`.Error) in try document.elements() }

        case .value:
            return nil
        }
    }

    internal func value() throws(DecodingError) -> IETF.RFC.`8259`.Value {
        switch source {
        case .value(let value):
            return value

        case .text(let document):
            return try text { () throws(IETF.RFC.`8259`.Error) in try document.value() }
        }
    }

    internal var isNull: Swift::Bool {
        switch source {
        case .value(let value): value.isNull
        case .text(let document): document.first == 0x6E
        }
    }

    internal func text<T>(_ read: () throws(IETF.RFC.`8259`.Error) -> T) throws(DecodingError) -> T {
        do throws(IETF.RFC.`8259`.Error) {
            return try read()
        } catch {
            throw corrupt("The JSON text could not be read here: \(error)")
        }
    }
}

extension JSON {

    public static func decode<T: Swift.Decodable, Bytes: Swift.Collection<Byte>>(
        _ type: T.Type = T.self,
        from bytes: Bytes
    ) throws(Swift.DecodingError) -> T {
        try decode(type, from: bytes, form: .codable, tally: nil)
    }

    package static func decode<T: Swift.Decodable, Bytes: Swift.Collection<Byte>>(
        _ type: T.Type,
        from bytes: Bytes,
        form: JSON.Form
    ) throws(Swift.DecodingError) -> T {
        try decode(type, from: bytes, form: form, tally: nil)
    }

    internal static func decode<T: Swift.Decodable, Bytes: Swift.Collection<Byte>>(
        _ type: T.Type,
        from bytes: Bytes,
        form: JSON.Form = .codable,
        tally: JSON.Decoder.Document.Tally?
    ) throws(Swift.DecodingError) -> T {
        let document: JSON.Decoder.Document
        do throws(IETF.RFC.`8259`.Error) {
            document = try JSON.Decoder.Document(checking: Swift.Array(bytes), tally: tally)
        } catch {
            throw .corrupt(.init(codingPath: [], debugDescription: "The given data was not valid JSON.", underlyingError: error))
        }
        return try JSON.Decoder(source: .text(document), codingPath: [], form: form).decoded(type)
    }
}

extension JSON.Decoder {

    internal var kind: Swift::String {
        switch source {
        case .value(.null): "null"
        case .value(.bool): "a boolean"
        case .value(.number): "a number"
        case .value(.string): "a string"
        case .value(.array): "an array"
        case .value(.object): "an object"

        case .text(let document):
            switch document.first {
            case 0x6E: "null"
            case 0x74, 0x66: "a boolean"
            case 0x22: "a string"
            case 0x5B: "an array"
            case 0x7B: "an object"
            default: "a number"
            }
        }
    }

    internal func mismatch<T>(_ type: T.Type) -> DecodingError {
        let context = DecodingError.Context(
            codingPath: codingPath,
            debugDescription: "Expected to decode \(type) but found \(kind) instead."
        )
        return isNull ? .missing(type, context) : .mismatch(type, context)
    }

    internal func corrupt(_ description: Swift::String) -> DecodingError {
        .corrupt(.init(codingPath: codingPath, debugDescription: description))
    }
}

extension JSON.Decoder {
    internal func string() throws(DecodingError) -> Swift::String {
        guard case .string(let string) = try value() else { throw mismatch(Swift::String.self) }
        return string
    }

    internal func bool() throws(DecodingError) -> Swift::Bool {
        guard case .bool(let bool) = try value() else { throw mismatch(Swift::Bool.self) }
        return bool
    }
}

extension JSON.Decoder {

    internal func integer<T: FixedWidthInteger>(
        _ type: T.Type
    ) throws(DecodingError) -> T {
        guard case .number(let number) = try value() else { throw mismatch(type) }
        if number.isFloatingPoint, let exact = T(number.original.string) { return exact }
        switch number.parsed {
        case .integer(let signed):
            guard let exact = T(exactly: signed) else { throw overflow(number, type) }
            return exact

        case .unsigned(let unsigned):
            guard let exact = T(exactly: unsigned) else { throw overflow(number, type) }
            return exact

        case .float(let float):
            guard float.isFinite, float == float.rounded() else {
                throw corrupt(
                    "JSON number \(number) is not representable as \(type) "
                        + "without discarding its fractional part."
                )
            }
            guard let exact = T(exactly: float) else { throw overflow(number, type) }
            return exact
        }
    }

    internal func floating<T: BinaryFloatingPoint>(
        _ type: T.Type
    ) throws(DecodingError) -> T {
        guard case .number(let number) = try value() else { throw mismatch(type) }
        let converted: T
        switch number.parsed {
        case .integer(let signed): converted = T(signed)
        case .unsigned(let unsigned): converted = T(unsigned)
        case .float(let float): converted = T(float)
        }
        guard converted.isFinite else { throw overflow(number, type) }
        if form == .represented, converted == 0, number.underflows { throw overflow(number, type) }
        return converted
    }

    internal func overflow<T>(
        _ number: IETF.RFC.`8259`.Number,
        _ type: T.Type
    ) -> DecodingError {
        corrupt("JSON number \(number) does not fit in \(type).")
    }
}

extension JSON.Decoder {

    internal func value<T: JSON.Represented>(as type: T.Type) throws(DecodingError) -> T {
        let found = try value()
        do throws(JSON.Unreadable) {
            return try type.represented(by: found)
        } catch {
            switch error {
            case .mismatch(let expected):
                let context = DecodingError.Context(codingPath: codingPath, debugDescription: "Expected to decode \(expected).")
                throw found.isNull ? .missing(expected, context) : .mismatch(expected, context)

            case .corrupt(let description): throw corrupt(description)
            }
        }
    }
}

extension JSON.Decoder {

    internal func decoded<T: Swift.Decodable>(
        _ type: T.Type
    ) throws(DecodingError) -> T {

        if form == .represented, let represented = type as? any JSON.Represented.Type,
            let exact = try value(as: represented) as? T
        {
            return exact
        }
        do {
            return try T(from: self)
        } catch let error as DecodingError {
            throw error
        } catch {
            throw .corrupt(
                .init(
                    codingPath: codingPath,
                    debugDescription: "\(type) threw an error that was not a DecodingError; it is preserved as the underlying error.",
                    underlyingError: error
                )
            )
        }
    }
}

extension IETF.RFC.`8259`.Number {

    internal var underflows: Swift::Bool {
        original.string.prefix { $0 != "e" && $0 != "E" }.contains { $0 != "0" && $0.isNumber }
    }
}
