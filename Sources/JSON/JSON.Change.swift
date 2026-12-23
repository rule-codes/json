extension JSON {

    @frozen public enum Change<Value> {
        case kept
        case removed
        case set(Value)
    }
}

extension JSON.Change {

    @inlinable
    public func applied(to held: Value?) -> Value? {
        switch self {
        case .kept: held
        case .removed: nil
        case .set(let value): value
        }
    }
}

extension JSON.Change: Sendable where Value: Sendable {}
extension JSON.Change: Swift.Equatable where Value: Swift.Equatable {}
extension JSON.Change: Swift.Hashable where Value: Swift.Hashable {}

extension JSON.Change: JSON.Coded where Value: JSON.Coded {

    @inlinable
    public static var coder: Coder<Value.Codec> { Coder(Value.coder) }
}
