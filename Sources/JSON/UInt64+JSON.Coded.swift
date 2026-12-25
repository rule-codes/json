extension UInt64: JSON.Coded {

    @inlinable
    public static var coder: JSON.Number<UInt64> { JSON.Number() }
}
