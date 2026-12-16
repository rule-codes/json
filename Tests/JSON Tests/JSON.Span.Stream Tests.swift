import JSON
import Testing

@Suite
struct `JSON.Span.Stream Tests` {
    @Test
    func `an array walked one element at a time gives each element as the whole document has it`() throws {
        let text = #"[{"name": "a", "lines": [1, 2]}, {"name": "b"}, 3, "four"]"#
        let whole = try JSON.parse(text)
        let bytes: [Byte] = Array(text.utf8).map { Byte($0) }
        var elements: [JSON] = []
        let span = bytes.span
        var events = JSON.Span.Stream(span)
        try events.expect(.arrayStart)
        elements.append(try JSON(events: &events))
        while let token = try events.next(), token != .arrayEnd {
            elements.append(try JSON(events: &events))
        }
        #expect(elements == whole.array)
    }
}
