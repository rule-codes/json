import IETF_RFC_8259
import JSON
import Testing

@Suite
struct `JSON.Number Width Tests` {
    private func text<Value: JSON.Coded>(_ value: Value) throws -> Swift::String {
        var bytes: [UInt8] = []
        try Value.coder.serialize(value, into: &bytes)
        return Swift::String(decoding: bytes, as: UTF8.self)
    }

    private func readsBack<Value: JSON.Coded & Equatable>(_ values: [Value]) throws {
        for value in values {
            #expect(try Value.coder.parse(text(value)) == value)
            #expect(try Value(json: value.json) == value)
        }
    }

    @Test
    func `each integer width reads back its limits`() throws {
        try readsBack([Int8.min, Int8.max])
        try readsBack([Int16.min, Int16.max])
        try readsBack([Int128.min, Int128(Int64.min), 0, Int128(UInt64.max), Int128.max])
        try readsBack([UInt8.min, UInt8.max])
        try readsBack([UInt16.min, UInt16.max])
        try readsBack([UInt128.min, UInt128(UInt64.max), UInt128.max])
        #expect(try text(Int128.min) == "-170141183460469231731687303715884105728")
        #expect(try text(UInt128.max) == "340282366920938463463374607431768211455")
    }

    @Test
    func `each width states whether it is an integer or a number`() {
        let integers = [
            Int8.coder.shape, Int16.coder.shape, Int128.coder.shape, UInt8.coder.shape, UInt16.coder.shape, UInt128.coder.shape,
        ]
        #expect(integers.allSatisfy { $0 == .integer })
        #expect(Float.coder.shape == .number)
    }

    @Test
    func `a float names its width where another value stands`() {
        let null = IETF.RFC.`8259`.Token.Kind.null.description
        #expect(throws: JSON.Error.typeMismatch(expected: "float32", got: "end of input")) { try JSON.Number<Float>().parse("") }
        #expect(throws: JSON.Error.typeMismatch(expected: "float32", got: null)) { try JSON.Number<Float>().parse("null") }
    }

    @Test
    func `an integer outside its range is a typed error`() {
        #expect(throws: JSON.Error.self) { try Int8(jsonString: "128") }
        #expect(throws: JSON.Error.self) { try Int8(jsonString: "-129") }
        #expect(throws: JSON.Error.self) { try Int16(jsonString: "32768") }
        #expect(throws: JSON.Error.self) { try UInt8(jsonString: "256") }
        #expect(throws: JSON.Error.self) { try UInt8(jsonString: "-1") }
        #expect(throws: JSON.Error.self) { try UInt16(jsonString: "65536") }
        #expect(throws: JSON.Error.self) { try Int128(jsonString: "170141183460469231731687303715884105728") }
        #expect(throws: JSON.Error.self) { try Int128(jsonString: "-170141183460469231731687303715884105729") }
        #expect(throws: JSON.Error.self) { try UInt128(jsonString: "340282366920938463463374607431768211456") }
        #expect(throws: JSON.Error.self) { try UInt128(jsonString: "-1") }
        #expect(throws: JSON.Error.self) { try Int128(jsonString: "1.5") }
        #expect(throws: JSON.Error.self) { try Int128(jsonString: "1e30") }
    }

    @Test
    func `a float reads back its limits in its own shortest text`() throws {
        try readsBack([Float.greatestFiniteMagnitude, -Float.greatestFiniteMagnitude, .leastNonzeroMagnitude, 0.1, 0])
        #expect(try text(Float(0.1)) == "0.1")
    }

    @Test
    func `a number outside a float is a typed error`() {
        #expect(throws: JSON.Error.self) { try Float(jsonString: "3.5e38") }
        #expect(throws: JSON.Error.self) { try Float(jsonString: "-1e39") }
        #expect(throws: JSON.Error.self) { try Float(jsonString: "\"1\"") }
        #expect(throws: JSON.Error.self) { try text(Float.infinity) }
    }

    #if !((os(macOS) || targetEnvironment(macCatalyst)) && arch(x86_64))
        @Test
        func `a half float reads back its limits and refuses what is above them`() throws {
            try readsBack([Float16.greatestFiniteMagnitude, -Float16.greatestFiniteMagnitude, .leastNonzeroMagnitude, 0.1])
            #expect(throws: JSON.Error.self) { try Float16(jsonString: "65520") }
            #expect(Float16.coder.shape == .number)
        }
    #endif
}
