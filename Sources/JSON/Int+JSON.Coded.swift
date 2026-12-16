extension Int: JSON.Coded {

    @inlinable
    public static var coder: JSON.Number<Int> { JSON.Number() }
}
