extension Bool: JSON.Coded {

    @inlinable
    public static var coder: JSON.Bool { JSON.Bool() }
}
