extension Float {

    @inlinable
    public init?(_ json: JSON) {
        guard case .number(let n) = json.raw else { return nil }
        guard let value = Float(n.original.string), value.isFinite else { return nil }
        self = value
    }
}
