extension UInt32: JSON.Coded {

    @inlinable
    public static var coder: JSON.Number<UInt32> { JSON.Number() }
}
