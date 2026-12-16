extension Int64: JSON.Coded {

    @inlinable
    public static var coder: JSON.Number<Int64> { JSON.Number() }
}
