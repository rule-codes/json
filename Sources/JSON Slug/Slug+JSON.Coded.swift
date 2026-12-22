#if Slug
    public import Coder
    public import JSON
    public import Slug

    extension Slug: JSON.Coded {

        @usableFromInline
        internal static func validated(_ text: consuming String) throws(JSON.Error) -> Slug {
            guard let slug = Slug(copy text) else { throw .typeMismatch(expected: "slug", got: "\"\(text)\"") }
            return slug
        }

        @usableFromInline
        internal static func text(_ slug: borrowing Slug) throws(JSON.Error) -> String {
            slug.description
        }

        @inlinable
        public static var coder: Map<String, Slug, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: validated, backward: text)
        }
    }
#endif
