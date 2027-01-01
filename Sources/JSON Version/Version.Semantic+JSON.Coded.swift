#if Version
    public import Coder
    public import JSON
    public import Version

    extension Version.Semantic: JSON.Coded {

        @usableFromInline
        internal static func validated(_ text: consuming String) throws(JSON.Error) -> Version.Semantic {
            guard let version = Version.Semantic(parsing: copy text) else { throw .typeMismatch(expected: "semantic version", got: "\"\(text)\"") }
            return version
        }

        @usableFromInline
        internal static func text(_ version: borrowing Version.Semantic) throws(JSON.Error) -> String {
            version.description
        }

        @inlinable
        public static var coder: Map<String, Version.Semantic, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: validated, backward: text)
        }
    }
#endif
