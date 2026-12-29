extension Int128: JSON.Coded {

    @inlinable
    public static var coder: JSON.Number<Int128> { JSON.Number() }
}
