#if CommonMark
    import CommonMark
    import JSON
    import JSON_CommonMark
    import Markdown
    import Testing

    enum `CommonMark Document JSON Tests` {}

    extension `CommonMark Document JSON Tests` {
        @Suite
        struct Test {

            @Test
            func `a document round-trips through its coder as its CommonMark text`() throws {
                let document = CommonMark.Document(html: "<h2>Notes</h2><p>One <em>two</em>.</p><ul><li>a</li><li>b</li></ul>")
                let text = String(decoding: try CommonMark.Document.coder.serialize(document), as: UTF8.self)
                #expect(text == "\"## Notes\\n\\nOne *two*.\\n\\n- a\\n- b\"")
                #expect(try CommonMark.Document.coder.parse(text) == document)
            }
        }
    }
#endif
