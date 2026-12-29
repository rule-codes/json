extension Float: JSON.Coded {

    @inlinable
    public static var coder: JSON.Number<Float> { JSON.Number() }
}
