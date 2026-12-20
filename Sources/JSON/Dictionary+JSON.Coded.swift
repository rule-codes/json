extension Dictionary: JSON.Coded where Key: JSON.Coded, Value: JSON.Coded {

    @inlinable
    public static var coder: JSON.Dictionary<Key.Codec, Value.Codec> { JSON.Dictionary(key: Key.coder, value: Value.coder) }
}
