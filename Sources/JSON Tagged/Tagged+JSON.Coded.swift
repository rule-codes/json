#if Tagged
    public import JSON
    public import Tagged

    extension Tagged: JSON.Serializable where Tag: ~Copyable & ~Escapable, Underlying: JSON.Serializable {

        @inlinable
        public static var shape: JSON.Shape { Underlying.shape }

        @inlinable
        public static func serialize(_ value: Tagged<Tag, Underlying>) -> JSON {
            Underlying.serialize(value.underlying)
        }

        @inlinable
        public static func deserialize(_ json: JSON) throws(JSON.Error) -> Tagged<Tag, Underlying> {
            Tagged(try Underlying.deserialize(json))
        }

        @inlinable
        public static func deserialize(events: inout JSON.Span.Stream) throws(JSON.Error) -> Tagged<Tag, Underlying> {
            Tagged(try Underlying.deserialize(events: &events))
        }
    }

    extension Tagged: JSON.Coded where Tag: ~Copyable & ~Escapable, Underlying: JSON.Serializable {

        @inlinable
        public static var coder: JSON.Serialized<Tagged<Tag, Underlying>> { JSON.Serialized() }
    }
#endif
