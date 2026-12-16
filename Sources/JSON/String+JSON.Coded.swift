extension String: JSON.Coded {

    @inlinable
    public static var coder: JSON.String { JSON.String() }
}
