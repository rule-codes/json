extension Dictionary: JSON.Coded where Key == Swift.String, Value: JSON.Coded {

    @inlinable
    public static var coder: JSON.Dictionary<Value.Codec> { JSON.Dictionary(Value.coder) }
}
