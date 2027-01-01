import JSON
import JSON_Standard_Library_Integration
import Standard_Library_Extensions_Test_Support
import Stream_Test_Support
import Testing

enum `JSON.ND Tests` {}

extension `JSON.ND Tests` {
    @Suite(.hang)
    struct Test {}
}

extension `JSON.ND Tests`.Test {
    struct Row: Codable, Equatable {
        var id: Int
    }

    @Test
    func `lines split at line feeds and skip empty lines`() throws {
        let text = [Byte](utf8: "{\"id\":1}\n\n{\"id\":2}\r\n\r\n{\"id\":3}")
        let rows = try JSON.ND.lines(text).map { line throws(DecodingError) in try JSON.decode(Row.self, from: line) }
        #expect(rows == [Row(id: 1), Row(id: 2), Row(id: 3)])
    }

    @Test
    func `no text has no lines`() {
        #expect(JSON.ND.lines([Byte]()).isEmpty)
        #expect(JSON.ND.lines([Byte](utf8: "\n\r\n")).isEmpty)
    }

    @Test
    func `encode gives the bytes decode takes`() throws {
        let bytes = try JSON.encode(Row(id: 7))
        #expect(try JSON.decode(Row.self, from: bytes) == Row(id: 7))
        #expect(bytes == [Byte](utf8: "{\"id\":7}"))
    }
}

extension `JSON.ND Tests` {
    typealias Messages = Stream.Messages<Stream.Memory.Reader, Stream.Lines<JSON, JSON.Error>>

    typealias Example = (bytes: [Byte], message: Result<JSON, JSON.Error>)

    static func text(_ text: Swift.String) -> [Byte] { text.utf8.map { Byte(bitPattern: $0) } }

    static func value(_ text: Swift.String) -> Result<JSON, JSON.Error> {
        do throws(JSON.Error) { return .success(try JSON.parse(text)) } catch { return .failure(error) }
    }

    static let examples: [Example] = [
        (text("{\"id\":1}\n"), value("{\"id\":1}")),
        (text("[1,2]\r\n"), value("[1,2]")),
        (text("not json\n"), value("not json")),
        (text("\"a\rb\"\n"), value("\"a\rb\"")),
    ]
}

extension `JSON.ND Tests`.Test {
    typealias Messages = `JSON.ND Tests`.Messages

    static func text(_ text: Swift.String) -> [Byte] { `JSON.ND Tests`.text(text) }

    static func value(_ text: Swift.String) -> Result<JSON, JSON.Error> { `JSON.ND Tests`.value(text) }

    func messages(_ input: Swift.String) async -> Messages {
        let pair = Stream.Memory.pair()
        #expect(await Stream.Laws.finish(pair.first.writer, sending: Self.text(input)) == nil)
        return Stream.Messages(pair.second.reader, JSON.ND.decoder, limit: 1024)
    }

    @Test
    func `the decoder keeps the laws of a message layer`() async {
        let examples = `JSON.ND Tests`.examples
        #expect(await Stream.Laws.pieces(of: JSON.ND.decoder, examples) == nil)
        #expect(await Stream.Laws.limit(of: JSON.ND.decoder, examples[1]) == nil)
        #expect(await Stream.Laws.skipping(of: JSON.ND.decoder, Self.text("\n"), examples[0]) == nil)
        #expect(await Stream.Laws.skipping(of: JSON.ND.decoder, Self.text("\r\n"), examples[0]) == nil)
        for example in examples { #expect(await Stream.Laws.surrender(of: JSON.ND.decoder, example) == nil) }
    }

    @Test(arguments: ["{\"id\":1}", "{\"id\":1}\r", "{\"id\":1}\n", "{\"id\":1}\r\n", "{\"id\":1}\n\n"])
    func `the last value needs no line end`(input: Swift.String) async throws {
        var messages = await messages(input)
        let first = try await messages.next()
        #expect(first == Self.value("{\"id\":1}"))
        let end = try await messages.next()
        #expect(end == nil)
    }

    @Test
    func `a bad line between two good ones is a failure, and the stream goes on`() async throws {
        var messages = await messages("{\"id\":1}\nnot json\n{\"id\":3}\n")
        let first = try await messages.next()
        #expect(first == Self.value("{\"id\":1}"))
        let bad = try await messages.next()
        let failed = if case .failure = bad { true } else { false }
        #expect(failed)
        let third = try await messages.next()
        #expect(third == Self.value("{\"id\":3}"))
        let end = try await messages.next()
        #expect(end == nil)
    }

    @Test
    func `a raw carriage return inside a string is a failure`() async throws {
        var messages = await messages("\"a\rb\"\n")
        let line = try await messages.next()
        let failed = if case .failure = line { true } else { false }
        #expect(failed)
    }

    @Test
    func `an end inside an object throws`() async throws {
        var messages = await messages("{\"id\":1}\n{\"id\":")
        let first = try await messages.next()
        #expect(first == Self.value("{\"id\":1}"))
        do throws(Messages.Failure) {
            _ = try await messages.next()
            Issue.record("a cut object looked like a value or an end")
        } catch {
            let failed = if case .message = error { true } else { false }
            #expect(failed)
        }
    }

    @Test
    func `a source that fails after the first of two values throws its failure`() async throws {
        let pair = Stream.Memory.pair()
        var writer = pair.first.writer
        try await Stream.Laws.send(&writer, Self.text("{\"id\":1}\n{\"id\":2"))
        _ = consume writer
        var messages = Stream.Messages(pair.second.reader, JSON.ND.decoder, limit: 1024)
        let first = try await messages.next()
        #expect(first == Self.value("{\"id\":1}"))
        do throws(Messages.Failure) {
            _ = try await messages.next()
            Issue.record("a failed source looked like a value or an end")
        } catch {
            let cut = if case .below(.cut) = error { true } else { false }
            #expect(cut)
        }
    }
}
