import JSON
import JSON_Standard_Library_Integration
import Testing

private struct Sparse: Decodable, Equatable {
    var texts: [String?] = []

    init(from decoder: any Swift.Decoder) throws {
        var container = try decoder.unkeyedContainer()
        while !container.isAtEnd {
            texts.append(try container.decodeNil() ? nil : container.decode(String.self))
        }
    }
}

private struct Beyond: Decodable {
    init(from decoder: any Swift.Decoder) throws {
        var container = try decoder.unkeyedContainer()
        _ = try container.decode(Int.self)
        _ = try container.decodeNil()
    }
}

private struct Twice: Encodable {
    enum Key: String, CodingKey { case first, second }

    let isKeyed: Bool

    func encode(to encoder: any Swift.Encoder) throws {
        if isKeyed {
            var first = encoder.container(keyedBy: Key.self)
            try first.encode(1, forKey: .first)
            var second = encoder.container(keyedBy: Key.self)
            try second.encode(2, forKey: .second)
        } else {
            var first = encoder.unkeyedContainer()
            try first.encode(1)
            var second = encoder.unkeyedContainer()
            try second.encode(2)
        }
    }
}

private struct Placed: Codable, Equatable {
    var path: [String]

    init(path: [String]) { self.path = path }

    init(from decoder: any Swift.Decoder) throws { path = try decoder.singleValueContainer().codingPath.map(\.stringValue) }

    func encode(to encoder: any Swift.Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(container.codingPath.map(\.stringValue).joined(separator: "."))
    }
}

private struct Spaced: Decodable, Equatable {
    var lists: [[Int]]
    var names: [String: Int]
    var none: [Int]
    var empty: [String: Int]
}

private struct Nothing: Decodable {
    init(from decoder: any Swift.Decoder) throws {}
}

private struct Largest: Decodable {
    init(from decoder: any Swift.Decoder) throws {
        var container = try decoder.unkeyedContainer()
        #expect(try container.decode(UInt128.self) == .max)
        #expect(try container.decode(Int128.self) == .min)
        #expect(container.isAtEnd && container.currentIndex == 2)
    }
}

@Suite struct `JSON.Decoder.Unkeyed Tests` {

    @Test func `the widest numbers are each read once`() throws {
        _ = try JSON.decode(Largest.self, from: [Byte](utf8: "[\(UInt128.max),\(Int128.min)]"))
    }

    @Test func `a whole number written with an exponent fits or is refused by its size`() throws {
        #expect(try JSON.decode(Int.self, from: [Byte](utf8: "1e3")) == 1000)
        #expect {
            try JSON.decode(Int8.self, from: [Byte](utf8: "1e3"))
        } throws: { error in
            guard case DecodingError.dataCorrupted(let context) = error else { return false }
            return context.debugDescription == "JSON number 1e3 does not fit in Int8."
        }
    }

    @Test func `a text nested too deep is refused before anything is read`() {
        func nested(_ count: Int) -> String { String(repeating: "[", count: count) + String(repeating: "]", count: count) }
        #expect(throws: DecodingError.self) { try JSON.decode(Nothing.self, from: [Byte](utf8: nested(513))) }
        #expect(throws: Never.self) { try JSON.decode(Nothing.self, from: [Byte](utf8: nested(512))) }
    }

    @Test(arguments: [("[1", IETF.RFC.`8259`.Error.Expected.arrayEnd), (#"{"a":1"#, .objectEnd)])
    func `a text that ends inside a list or an object says which end is missing`(text: String, end: IETF.RFC.`8259`.Error.Expected) {
        #expect {
            try JSON.decode(Nothing.self, from: [Byte](utf8: text))
        } throws: { error in
            guard case DecodingError.dataCorrupted(let context) = error,
                case .unexpectedEndOfInput(_, let expected)? = context.underlyingError as? IETF.RFC.`8259`.Error
            else { return false }
            return expected == end
        }
    }

    @Test func `a single value knows its place, reading and writing`() throws {
        let placed = try JSON.decode([String: [Placed]].self, from: [Byte](utf8: #"{"a":[1,2]}"#))
        #expect(placed == ["a": [Placed(path: ["a", "0"]), Placed(path: ["a", "1"])]])
        #expect(try JSON.encode(["a": [Placed(path: [])]]) == [Byte](utf8: #"{"a":["a.0"]}"#))
    }

    @Test func `space may stand around every token`() throws {
        let text = "\n{ \"lists\" : [ [ 1 , 2 ] , [ ] ] , \"names\" : { \"a\" : 1 , \"b\" : 2 } , \"none\" : [ ] , \"empty\" : { } , \"more\" : { \"x\" : [ ] } } \t"
        let spaced = try JSON.decode(Spaced.self, from: [Byte](utf8: text))
        #expect(spaced == Spaced(lists: [[1, 2], []], names: ["a": 1, "b": 2], none: [], empty: [:]))
    }

    @Test func `a list says of each element whether it is null, and steps over only a null`() throws {
        let sparse = try JSON.decode(Sparse.self, from: [Byte](utf8: #"["a",null,"b"]"#))
        #expect(sparse.texts == ["a", nil, "b"])
    }

    @Test func `past its end a list has no element, not even a null`() {
        #expect {
            try JSON.decode(Beyond.self, from: [Byte](utf8: "[7]"))
        } throws: { error in
            guard case DecodingError.valueNotFound(_, let context) = error else { return false }
            return context.debugDescription == "Unkeyed container is at end: 1 element(s) available."
                && context.codingPath.map(\.intValue) == [1]
        }
    }

    @Test(arguments: [("true", "a boolean"), ("false", "a boolean"), (#""x""#, "a string"), ("[]", "an array"), ("{}", "an object"), ("-1", "a number")])
    func `a mismatch names the kind it found, in text and in a value`(text: String, kind: String) throws {
        let refused: (any Swift.Error) -> Bool = { error in
            guard case DecodingError.typeMismatch(_, let context) = error else { return false }
            return context.debugDescription.hasSuffix("but found \(kind) instead.")
        }
        let json = try JSON.parse(text)
        if kind == "a boolean" {
            #expect { try JSON.decode(String.self, from: [Byte](utf8: text)) } throws: { refused($0) }
            #expect { try json.decode(String.self) } throws: { refused($0) }
        } else {
            #expect { try JSON.decode(Bool.self, from: [Byte](utf8: text)) } throws: { refused($0) }
            #expect { try json.decode(Bool.self) } throws: { refused($0) }
        }
    }

    @Test func `the largest unsigned number does not fit a signed one, and is near a double`() throws {
        let bytes = [Byte](utf8: "18446744073709551615")
        #expect(try JSON.decode(UInt64.self, from: bytes) == .max)
        #expect(try JSON.decode(Double.self, from: bytes) == 18_446_744_073_709_551_616)
        #expect {
            try JSON.decode(Int64.self, from: bytes)
        } throws: { error in
            guard case DecodingError.dataCorrupted(let context) = error else { return false }
            return context.debugDescription == "JSON number 18446744073709551615 does not fit in Int64."
        }
    }

    @Test func `a container asked for twice is one container`() throws {
        #expect(try JSON.encode(Twice(isKeyed: true)) == [Byte](utf8: #"{"first":1,"second":2}"#))
        #expect(try JSON.encode(Twice(isKeyed: false)) == [Byte](utf8: "[1,2]"))
    }
}
