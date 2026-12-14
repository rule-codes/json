#if Domain
    public import Domain
    public import JSON

    extension Domain: JSON.Serializable {

        @inlinable
        public static var shape: JSON.Shape { .string }

        @inlinable
        public static func serialize(_ value: Domain) -> JSON {
            .string(value.name)
        }

        @inlinable
        public static func deserialize(_ json: JSON) throws(JSON.Error) -> Domain {
            try validated(try String.deserialize(json))
        }

        @inlinable
        public static func deserialize(events: inout JSON.Span.Stream) throws(JSON.Error) -> Domain {
            try validated(try String.deserialize(events: &events))
        }

        @usableFromInline
        internal static func validated(_ text: String) throws(JSON.Error) -> Domain {
            do throws(Domain.Error) {
                return try Domain(text)
            } catch {
                throw .typeMismatch(expected: "domain name", got: "\"\(text)\"")
            }
        }
    }

    extension Domain: JSON.Coded {

        @inlinable
        public static var coder: JSON.Serialized<Domain> { JSON.Serialized() }
    }
#endif
