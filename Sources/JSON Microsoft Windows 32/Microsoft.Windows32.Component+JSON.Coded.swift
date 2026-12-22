#if Microsoft_Windows_32 && os(Windows)
    public import Coder
    public import JSON
    public import Microsoft_Windows_32_Kernel_File

    extension Microsoft.Windows32.Component {

        @usableFromInline
        internal static func validated(_ text: consuming Swift::String) throws(JSON.Error) -> Microsoft.Windows32.Component {
            do throws(Microsoft.Windows32.Component.Error) {
                return try Microsoft.Windows32.Component(copy text)
            } catch {
                throw .typeMismatch(expected: "file name", got: "\"\(text)\" (\(error))")
            }
        }

        @usableFromInline
        internal static func jsonText(_ value: borrowing Microsoft.Windows32.Component) throws(JSON.Error) -> Swift::String {
            value.string
        }
    }

    extension Microsoft.Windows32.Component: JSON.Coded {

        @inlinable
        public static var coder: Map<Swift::String, Microsoft.Windows32.Component, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: validated, backward: jsonText)
        }
    }
#endif
