#if Version
    public import Coder
    public import JSON
    public import Version

    extension Version.Opaque: JSON.Coded {

        @usableFromInline
        internal static func opaque(_ text: consuming String) throws(JSON.Error) -> Version.Opaque {
            Version.Opaque(text)
        }

        @usableFromInline
        internal static func text(_ opaque: borrowing Version.Opaque) throws(JSON.Error) -> String {
            opaque.value
        }

        @inlinable
        public static var coder: Map<String, Version.Opaque, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: opaque, backward: text)
        }
    }
#endif
