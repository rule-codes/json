#if Tagged
    public import Coder
    public import JSON
    public import Tagged

    extension Tagged: JSON.Coded where Tag: ~Copyable & ~Escapable, Underlying: JSON.Coded {

        @inlinable
        public static var coder: Map<Underlying, Tagged<Tag, Underlying>, JSON.Error>.Coder<Underlying.Codec> {
            Map.Coder(
                upstream: Underlying.coder,
                forward: { (value: consuming Underlying) throws(JSON.Error) in Tagged(value) },
                backward: { (tagged: borrowing Tagged<Tag, Underlying>) throws(JSON.Error) in tagged.underlying }
            )
        }
    }
#endif
