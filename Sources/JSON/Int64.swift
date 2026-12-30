extension Int64 {

    @inlinable
    public init?(_ json: JSON) {
        guard case .number(let n) = json.raw else { return nil }
        self.init(exactly: n)
    }
}
