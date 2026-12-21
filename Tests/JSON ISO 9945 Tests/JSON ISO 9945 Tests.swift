#if ISO_9945 && !os(Windows)
    import Coder
    import ISO_9945_Kernel_File
    import JSON
    import JSON_ISO_9945
    import Testing

    extension ISO.`9945`.Filename {
        @Suite
        struct Coding {
            @Suite
            struct Unit {}
        }
    }

    extension ISO.`9945`.Filename.Coding.Unit {
        static var coder: Map<Swift::String, ISO.`9945`.Filename, JSON.Error>.Coder<JSON.String> {
            ISO.`9945`.Filename.coder
        }

        @Test
        func `a file name round-trips as its text`() throws {
            let name = try ISO.`9945`.Filename("report.pdf")
            let text = #""report.pdf""#
            #expect(Swift::String(decoding: try Self.coder.serialize(name), as: UTF8.self) == text)
            #expect(try Self.coder.parse(text) == name)
        }

        @Test
        func `a text with a path separator is refused`() {
            #expect(throws: JSON.Error.self) { try Self.coder.parse(#""a/b.pdf""#) }
        }

        @Test
        func `an empty text is refused`() {
            #expect(throws: JSON.Error.self) { try Self.coder.parse(#""""#) }
        }
    }
#endif
