import IETF_RFC_8259
import JSON

extension JSON.Decoder {

    internal struct Keyed<Key: CodingKey> {

        internal let index: [IETF.RFC.`8259`.Object.Name: JSON.Decoder.Source]

        internal let names: [Swift::String]

        internal let codingPath: [any CodingKey]

        internal let form: JSON.Form

        internal init(members: [(key: Swift::String, source: JSON.Decoder.Source)], in decoder: JSON.Decoder) {
            var index: [IETF.RFC.`8259`.Object.Name: JSON.Decoder.Source] = [:]
            var names: [Swift::String] = []
            index.reserveCapacity(members.count)
            names.reserveCapacity(members.count)
            for member in members {
                let name = IETF.RFC.`8259`.Object.Name(member.key)
                guard index[name] == nil else { continue }
                index[name] = member.source
                names.append(member.key)
            }
            self.index = index
            self.names = names
            self.codingPath = decoder.codingPath
            self.form = decoder.form
        }

    }
}

extension JSON.Decoder.Keyed {

    internal func decoder(for key: Key) throws(DecodingError) -> JSON.Decoder {
        guard let found = index[IETF.RFC.`8259`.Object.Name(key.stringValue)] else {
            throw .keyNotFound(
                key,
                DecodingError.Context(
                    codingPath: codingPath,
                    debugDescription:
                        "No value associated with key \(key.stringValue)."
                )
            )
        }
        return JSON.Decoder(source: found, codingPath: codingPath + [key], form: form)
    }
}

extension JSON.Decoder.Keyed: KeyedDecodingContainerProtocol {

    internal var allKeys: [Key] {
        names.compactMap(Key.init(stringValue:))
    }

    internal func contains(_ key: Key) -> Swift::Bool {
        index[IETF.RFC.`8259`.Object.Name(key.stringValue)] != nil
    }

    internal func decodeNil(forKey key: Key) throws(DecodingError) -> Swift::Bool {
        try decoder(for: key).isNull
    }

    internal func decode(_ type: Swift::Bool.Type, forKey key: Key) throws(DecodingError) -> Swift::Bool {
        try decoder(for: key).bool()
    }

    internal func decode(_ type: Swift::String.Type, forKey key: Key) throws(DecodingError) -> Swift::String {
        try decoder(for: key).string()
    }

    internal func decode(_ type: Double.Type, forKey key: Key) throws(DecodingError) -> Double {
        try decoder(for: key).floating(type)
    }

    internal func decode(_ type: Float.Type, forKey key: Key) throws(DecodingError) -> Float {
        try decoder(for: key).floating(type)
    }

    internal func decode(_ type: Int.Type, forKey key: Key) throws(DecodingError) -> Int {
        try decoder(for: key).integer(type)
    }

    internal func decode(_ type: Int8.Type, forKey key: Key) throws(DecodingError) -> Int8 {
        try decoder(for: key).integer(type)
    }

    internal func decode(_ type: Int16.Type, forKey key: Key) throws(DecodingError) -> Int16 {
        try decoder(for: key).integer(type)
    }

    internal func decode(_ type: Int32.Type, forKey key: Key) throws(DecodingError) -> Int32 {
        try decoder(for: key).integer(type)
    }

    internal func decode(_ type: Int64.Type, forKey key: Key) throws(DecodingError) -> Int64 {
        try decoder(for: key).integer(type)
    }

    internal func decode(_ type: UInt.Type, forKey key: Key) throws(DecodingError) -> UInt {
        try decoder(for: key).integer(type)
    }

    internal func decode(_ type: UInt8.Type, forKey key: Key) throws(DecodingError) -> UInt8 {
        try decoder(for: key).integer(type)
    }

    internal func decode(_ type: UInt16.Type, forKey key: Key) throws(DecodingError) -> UInt16 {
        try decoder(for: key).integer(type)
    }

    internal func decode(_ type: UInt32.Type, forKey key: Key) throws(DecodingError) -> UInt32 {
        try decoder(for: key).integer(type)
    }

    internal func decode(_ type: UInt64.Type, forKey key: Key) throws(DecodingError) -> UInt64 {
        try decoder(for: key).integer(type)
    }

    internal func decode(_ type: Int128.Type, forKey key: Key) throws(DecodingError) -> Int128 {
        try decoder(for: key).integer(type)
    }

    internal func decode(_ type: UInt128.Type, forKey key: Key) throws(DecodingError) -> UInt128 {
        try decoder(for: key).integer(type)
    }

    internal func decode<T: Swift.Decodable>(
        _ type: T.Type,
        forKey key: Key
    ) throws(DecodingError) -> T {
        try decoder(for: key).decoded(type)
    }

    internal func nestedContainer<Nested: CodingKey>(
        keyedBy type: Nested.Type,
        forKey key: Key
    ) throws(DecodingError) -> KeyedDecodingContainer<Nested> {
        try decoder(for: key).container(keyedBy: type)
    }

    internal func nestedUnkeyedContainer(
        forKey key: Key
    ) throws(DecodingError) -> any UnkeyedDecodingContainer {
        try decoder(for: key).unkeyedContainer()
    }

    internal func superDecoder() throws(DecodingError) -> any Swift.Decoder {
        let key = JSON.Decoder.Key.super
        guard let found = index[IETF.RFC.`8259`.Object.Name(key.stringValue)] else {
            throw DecodingError.keyNotFound(
                key,
                DecodingError.Context(
                    codingPath: codingPath,
                    debugDescription:
                        "No superclass value associated with key \(key.stringValue)."
                )
            )
        }
        return JSON.Decoder(source: found, codingPath: codingPath + [key], form: form)
    }

    internal func superDecoder(forKey key: Key) throws(DecodingError) -> any Swift.Decoder {
        try decoder(for: key)
    }
}
