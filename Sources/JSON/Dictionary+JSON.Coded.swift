extension Dictionary: JSON.Coded where Key: JSON.Coded, Key.Codec: JSON.Keying, Value: JSON.Coded {

    @inlinable
    public static var coder: JSON.Dictionary<Key.Codec, Value.Codec> { JSON.Dictionary(key: Key.coder, value: Value.coder) }
}
