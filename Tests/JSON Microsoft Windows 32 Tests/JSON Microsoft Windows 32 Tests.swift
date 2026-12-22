#if Microsoft_Windows_32 && os(Windows)
    import Coder
    import JSON
    import JSON_Microsoft_Windows_32
    import Microsoft_Windows_32_Kernel_File
    import Testing

    extension Microsoft.Windows32.Component {
        @Suite
        struct Coding {
            @Suite
            struct Unit {}
        }
    }

    extension Microsoft.Windows32.Component.Coding.Unit {
        static var coder: Map<Swift::String, Microsoft.Windows32.Component, JSON.Error>.Coder<JSON.String> {
            Microsoft.Windows32.Component.coder
        }

        @Test
        func `a file name round-trips as its text`() throws {
            let name = try Microsoft.Windows32.Component("report.pdf")
            let text = #""report.pdf""#
            #expect(Swift::String(decoding: try Self.coder.serialize(name), as: UTF8.self) == text)
            #expect(try Self.coder.parse(text) == name)
        }

        @Test
        func `a text with a path separator is refused`() {
            #expect(throws: JSON.Error.self) { try Self.coder.parse(#""a\\b.pdf""#) }
        }

        @Test
        func `an empty text is refused`() {
            #expect(throws: JSON.Error.self) { try Self.coder.parse(#""""#) }
        }
    }
#endif
