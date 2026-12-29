extension UInt8: JSON.Coded {

    @inlinable
    public static var coder: JSON.Number<UInt8> { JSON.Number() }
}
