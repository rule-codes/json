extension UInt128: JSON.Coded {

    @inlinable
    public static var coder: JSON.Number<UInt128> { JSON.Number() }
}
