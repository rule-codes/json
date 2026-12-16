extension Double: JSON.Coded {

    @inlinable
    public static var coder: JSON.Number<Double> { JSON.Number() }
}
