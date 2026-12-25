extension Int32: JSON.Coded {

    @inlinable
    public static var coder: JSON.Number<Int32> { JSON.Number() }
}
