#if CommonMark
    public import CommonMark
    public import Coder
    public import JSON
    import Markdown

    extension CommonMark.Document: JSON.Coded {

        @usableFromInline
        internal static func parsed(_ text: consuming String) throws(JSON.Error) -> CommonMark.Document {
            CommonMark.Document(CommonMark.Parser().parse(text))
        }

        @usableFromInline
        internal static func text(_ document: borrowing CommonMark.Document) throws(JSON.Error) -> String {
            document.markdown
        }

        @inlinable
        public static var coder: Map<String, CommonMark.Document, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: parsed, backward: text)
        }
    }
#endif
