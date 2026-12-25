public import JSON

extension JSON {

    public static func encode<T: Swift.Encodable>(
        _ value: T,
        options: IETF.RFC.`8259`.Encode.Options = IETF.RFC.`8259`.Encode.Options()
    ) throws(Swift.EncodingError) -> [Byte] {
        var bytes = JSON.Encode.Bytes()
        IETF.RFC.`8259`.Encode.encode(IETF.RFC.`8259`.Value(try JSON(encoding: value)), into: &bytes, options: options)
        return bytes.storage
    }
}

extension JSON {

    public func decode<T: Swift.Decodable>(
        _ type: T.Type = T.self
    ) throws(Swift.DecodingError) -> T {
        try JSON.Decoder(source: .value(value), codingPath: [], form: .codable).decoded(type)
    }
}

extension JSON {

    public init<T: Swift.Encodable>(
        encoding value: T
    ) throws(Swift.EncodingError) {
        try self.init(encoding: value, form: .codable)
    }

    package init<T: Swift.Encodable>(
        encoding value: T,
        form: JSON.Form
    ) throws(Swift.EncodingError) {
        let node = JSON.Encoder.Node()
        try JSON.Encoder(node: node, codingPath: [], form: form).encoded(value)
        if form == .represented, case .empty = node.state {
            throw .invalidValue(
                value,
                Swift::EncodingError.Context(codingPath: [], debugDescription: "Top-level \(T.self) did not encode any values.")
            )
        }
        self.init(node.value)
    }
}
