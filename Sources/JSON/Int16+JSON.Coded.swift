extension Int16: JSON.Coded {

    @inlinable
    public static var coder: JSON.Number<Int16> { JSON.Number() }
}
