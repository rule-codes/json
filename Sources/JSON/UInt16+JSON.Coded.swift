extension UInt16: JSON.Coded {

    @inlinable
    public static var coder: JSON.Number<UInt16> { JSON.Number() }
}
