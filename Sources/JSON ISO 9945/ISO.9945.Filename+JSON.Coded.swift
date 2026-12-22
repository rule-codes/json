#if ISO_9945 && !os(Windows)
    public import Coder
    public import ISO_9945_Kernel_File
    public import JSON

    extension ISO.`9945`.Filename {

        @usableFromInline
        internal static func validated(_ text: consuming Swift::String) throws(JSON.Error) -> ISO.`9945`.Filename {
            do throws(ISO.`9945`.Filename.Error) {
                return try ISO.`9945`.Filename(copy text)
            } catch {
                throw .typeMismatch(expected: "file name", got: "\"\(text)\" (\(error))")
            }
        }

        @usableFromInline
        internal static func jsonText(_ value: borrowing ISO.`9945`.Filename) throws(JSON.Error) -> Swift::String {
            value.string
        }
    }

    extension ISO.`9945`.Filename: JSON.Coded {

        @inlinable
        public static var coder: Map<Swift::String, ISO.`9945`.Filename, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: validated, backward: jsonText)
        }
    }
#endif
