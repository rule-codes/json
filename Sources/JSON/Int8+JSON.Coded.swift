extension Int8: JSON.Coded {

    @inlinable
    public static var coder: JSON.Number<Int8> { JSON.Number() }
}
