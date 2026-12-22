import IETF_RFC_8259
import Testing

@testable import JSON

private enum Colour: String, JSON.Coded, CaseIterable {
    case red
    case green

    static var coder: JSON.Raw<Colour, JSON.String> { JSON.Raw(JSON.String()) }
}

private struct Flag: JSON.Coding {
    typealias Input = JSON.Span.Stream
    typealias Output = Bool
    typealias Buffer = [UInt8]
    typealias Failure = JSON.Error

    func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Bool {
        try JSON.Bool().parse(&input)
    }

    func serialize(_ output: borrowing Bool, into buffer: inout [UInt8]) throws(JSON.Error) {
        buffer.append(contentsOf: (copy output ? "true" : "false").utf8)
    }
}

@Suite struct `JSON.Reading Tests` {
    @Test func `a value says which kind it is and hands out its members`() throws {
        let json = try JSON.parse(#"{"a":true,"b":1,"c":"x","d":[],"e":{}}"#)
        #expect(json.isObject && !json.isArray)
        #expect(json["a"].isBool && !json["b"].isBool)
        #expect(json["b"].isNumber && !json["c"].isNumber)
        #expect(json["c"].isString && !json["a"].isString)
        #expect(json["d"].isArray && !json["c"].isObject)
        #expect(json.object?.map(\.key) == ["a", "b", "c", "d", "e"])
        #expect(json.dictionary?.count == 5)
        #expect(json["a"].object == nil)
        #expect(json.count == 5)
        #expect(json["c"].count == nil)
        #expect(json["d"].isEmpty == true)
        #expect(json["b"].isEmpty == nil)
    }

    @Test func `numbers and text convert to Swift values only from their own kind`() throws {
        let number = try JSON.parse("12")
        let text = try JSON.parse(#""x""#)
        #expect(Float(number) == 12)
        #expect(Float(text) == nil)
        #expect(Int64(number) == 12)
        #expect(Int64(text) == nil)
        #expect(String(text) == "x")
        #expect(String(number).isEmpty)
        let present: JSON? = text
        let absent: JSON? = nil
        #expect(String(present) == "x")
        #expect(String(absent) == nil)
    }

    @Test func `parsing reads bytes, prepared options and every kind of string alike`() throws {
        let text = "[1]"
        let bytes = [Byte](utf8: text)
        let scattered = [Byte](utf8: "]1[").reversed()
        let expected = try JSON.parse(text)
        #expect(try JSON.parse(bytes) == expected)
        #expect(try JSON.parse(scattered) == expected)
        let prepared = JSON.Parse().prepared(depth: 4)
        #expect(try prepared.parse(text) == expected)
        #expect(try prepared.parse(bytes) == expected)
        #expect(throws: JSON.Error.self) { try prepared.parse("[[[[[1]]]]]") }
        #expect(try JSON.Decode.parse(scattered) == expected.raw)
        #expect(try JSON.Decode.parse(Substring(text)) == expected.raw)
        #expect(throws: (any Swift.Error).self) { try JSON.Decode.parse(Substring("[")) }
    }

    @Test func `a coded value reads from bytes without contiguous storage`() throws {
        let bytes = [Byte](utf8: #""x""#)
        #expect(try String.from(eventDecodingJsonBytes: bytes.reversed()) == "x")
        #expect(try String(jsonBytes: bytes) == "x")
    }

    @Test func `a raw-value type is coded as its raw value and refuses an unknown one`() throws {
        #expect(try Colour.coder.json(.green) == JSON.parse(#""green""#))
        #expect(try Colour(json: JSON.parse(#""red""#)) == .red)
        #expect(throws: JSON.Error.self) { try Colour(json: JSON.parse(#""blue""#)) }
    }

    @Test func `the value coder is the RFC 8259 value's coder`() {
        #expect(IETF.RFC.`8259`.Value.coder == JSON.Coder())
    }

    @Test func `a stream that has read nothing says so`() throws {
        let bytes = [Byte](utf8: "1")
        let span = bytes.span
        var stream = JSON.Span.Stream(span)
        let before = stream.isUnforkedAtPositionZero
        #expect(before)
        _ = try stream.next()
        let after = stream.isUnforkedAtPositionZero
        #expect(!after)
    }

    @Test func `the encoder's byte buffer behaves as a collection of UTF-8 units`() {
        var bytes = JSON.Encode.Bytes()
        bytes.append(contentsOf: Array("abc".utf8))
        #expect(bytes.startIndex == 0)
        #expect(bytes.endIndex == 3)
        #expect(bytes[1] == UInt8(ascii: "b"))
        #expect(bytes.index(after: 1) == 2)
        bytes.replaceSubrange(0..<1, with: Array("z".utf8))
        #expect(Array(bytes) == Array("zbc".utf8))
    }

    @Test func `a coding that states no shape takes any value and omits none`() throws {
        #expect(Flag().shape == .any)
        #expect(!Flag().omits(true))
        #expect(try Flag().parse("true"))
    }

    #if Macros
        @Test func `an empty object lacks a required member`() {
            #expect(throws: JSON.Error.self) { try `JSON.Object Tests`.Single(jsonString: "{}") }
        }
    #endif

    @Test func `a located error names its offset`() {
        do throws(JSON.Error.Located) {
            _ = try JSON.Parse().located().parse("[1,]")
            Issue.record("the trailing comma was accepted")
        } catch {
            #expect(error.description.hasPrefix("at offset "))
        }
    }
}
