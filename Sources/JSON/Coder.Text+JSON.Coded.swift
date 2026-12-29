public import Coder

extension Coder.Text where Value: JSON.Coded {

    @inlinable
    public init(text: Swift::String) {
        self.init(text) { (text: Swift::String) throws(JSON.Error) in
            do throws(JSON.Error) {
                return try Value.coder.parse(json: .string(text))
            } catch {
                let json = try JSON.parse(text)
                guard json.isNumber else { throw error }
                return try Value.coder.parse(json: json)
            }
        }
    }

    @inlinable
    public init(_ value: Value) throws(JSON.Error) {
        try self.init(value) { (value: Value) throws(JSON.Error) in
            let json = try Value.serialize(value)
            return json.value.string ?? Swift::String(decoding: JSON.Encode.encode(json.value), as: UTF8.self)
        }
    }
}

extension Coder.Text: JSON.Coded where Value: JSON.Coded {

    @inlinable
    public static var coder: Map<Swift::String, Self, JSON.Error>.Coder<JSON.String> {
        Map.Coder(
            upstream: JSON.String(),
            forward: { (text: consuming Swift::String) throws(JSON.Error) in Self(text: text) },
            backward: { (value: borrowing Self) throws(JSON.Error) in value.text }
        )
    }
}
