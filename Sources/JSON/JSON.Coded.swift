public import Coder

extension JSON {

    public protocol Coded: JSON.Serializable {
        associatedtype Coder: JSON.Coding<Self>

        static var coder: Coder { get }
    }
}

extension JSON.Coded {

    @inlinable
    public static func serialize(_ value: Self) -> JSON {
        do throws(JSON.Error) {
            var bytes: [UInt8] = []
            try Self.coder.serialize(value, into: &bytes)
            return try JSON.parse(bytes.map { Byte($0) })
        } catch {
            preconditionFailure("\(Self.self).coder wrote text that is not JSON: \(error)")
        }
    }

    @inlinable
    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        let bytes = json.serialize(as: [UInt8].self).map { Byte($0) }
        return try Self.coder.parse(bytes.span)
    }

    @inlinable
    public static func deserialize(events: inout JSON.Span.Stream) throws(JSON.Error) -> Self {
        try Self.coder.parse(&events)
    }
}
