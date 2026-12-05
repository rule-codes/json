extension Int64 {

    @inlinable
    public init?(_ json: JSON) {
        guard case .number(let n) = json.raw else { return nil }
        guard let value = n.int64 else { return nil }
        self = value
    }
}
