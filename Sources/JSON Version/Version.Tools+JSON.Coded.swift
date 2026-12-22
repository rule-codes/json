#if Version
    public import Coder
    public import JSON
    public import Version

    extension Version.Tools: JSON.Coded {

        @usableFromInline
        internal static func validated(_ text: consuming String) throws(JSON.Error) -> Version.Tools {
            guard let tools = Version.Tools(parsing: copy text) else { throw .typeMismatch(expected: "tools version", got: "\"\(text)\"") }
            return tools
        }

        @usableFromInline
        internal static func text(_ tools: borrowing Version.Tools) throws(JSON.Error) -> String {
            tools.description
        }

        @inlinable
        public static var coder: Map<String, Version.Tools, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: validated, backward: text)
        }
    }
#endif
