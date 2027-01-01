#if Macros
    import Coder
    import Coder_Macros
    import Coder_Test_Support
    import IETF_RFC_8949
    import JSON
    import JSON_Macros
    import Testing

    private typealias CBOR = IETF.RFC.`8949`

    private enum Step: Swift::String, JSON.Coded, IETF.RFC.`8949`.Coded {
        case first
        case second = "the second"
    }

    @Coded(CBOR.Format.self)
    private struct Box<Value: JSON.Coded & IETF.RFC.`8949`.Coded>: CBOR.Coded {
        var value: Value
        var optional: Value?
        @Named("all") var list: [Value]
    }

    @Coded(CBOR.Format.self)
    private struct Account: CBOR.Coded, Equatable {
        var id: Int
        @Named("full_name") var name: Swift::String
        var note: Swift::String?
        var address: Address
        @Absent([]) var earlier: [Address]
    }

    @Coded(CBOR.Format.self)
    private enum Figure: CBOR.Coded, Coder::Coder.Figure {
        case circle(radius: Double)
        case label(Swift::String, at: [Int])
        case weight(Int?)
        case nothing
    }

    @Coded(CBOR.Format.self)
    private enum Signal: CBOR.Coded, Coder::Coder.Signal {
        case red, green
    }

    @Coded(CBOR.Format.self)
    private enum Word: Swift::String, CBOR.Coded, Coder::Coder.Ranked {
        case low
        case high = "the highest"
    }

    @Coded(CBOR.Format.self)
    private enum Number: Int, CBOR.Coded, Coder::Coder.Ranked {
        case low
        case high = 9
    }

    @Coded(CBOR.Format.self)
    private struct Address: CBOR.Coded, Equatable {
        var street: Swift::String
        var number: Int
    }

    @Coded
    private struct Pin: CBOR.Coded, Equatable {
        var code: Int

        static func parse(_ input: inout CBOR.Stream) throws(CBOR.Error) -> Pin { Pin(code: try Int.parse(&input)) }

        static func serialize(_ output: borrowing Pin, into buffer: inout CBOR.Writer) throws(CBOR.Error) {
            try Int.serialize(output.code, into: &buffer)
        }
    }

    @Suite struct `JSON.Format Tests` {

        private func text<T: JSON.Coded>(_ value: T) throws -> Swift::String {
            var bytes: [UInt8] = []
            try T.coder.serialize(value, into: &bytes)
            return Swift::String(decoding: bytes, as: UTF8.self)
        }

        private func check<T: JSON.Coded & IETF.RFC.`8949`.Coded>(_ sample: Coder::Coder.Sample<T>) throws {
            for value in sample.values {
                let member = try text(value)
                #expect(sample.isSame(try T.coder.parse(member), value), "\(T.self): \(value)")

                let box = Box(value: value, optional: nil, list: [value, value])
                let json = try text(box)
                #expect(json == #"{"value":\#(member),"optional":null,"all":[\#(member),\#(member)]}"#)
                #expect(try text(Box<T>.coder.parse(json)) == json)

                let cbor = try Box.write(box)
                let read = try Box<T>.read(cbor.span)
                #expect(sample.isSame(read.value, value), "\(T.self): \(value)")
                #expect(try text(read) == json, "\(T.self): \(value)")
            }
        }

        private func check<each T: JSON.Coded & IETF.RFC.`8949`.Coded>(_ samples: Coder::Coder.Samples<repeat each T>) throws {
            repeat try check(each samples.types)
        }

        @Test func `each type of the shared list is a member of one record, as JSON and as CBOR`() throws {
            try check(Coder::Coder.members)
            try check(Coder::Coder.cases(Figure.self, Signal.self, Word.self, Number.self))
            try check(Coder::Coder.Sample([Step.first, .second]))
            try check(Coder::Coder.Sample([[Step.first: [1], .second: []]]))
        }

        @Test func `one annotation gives a record the same members in both formats`() throws {
            let address = Address(street: "Kade", number: 7)
            let account = Account(id: 9, name: "Ann \"A\" é", note: nil, address: address, earlier: [address])
            let json = #"{"id":9,"full_name":"Ann \"A\" é","note":null,"address":{"street":"Kade","number":7},"earlier":[{"street":"Kade","number":7}]}"#
            #expect(try text(account) == json)
            #expect(try Account.coder.parse(json) == account)
            let bytes = try Account.write(account)
            #expect(try Account.read(bytes.span) == account)
            #expect(try CBOR.decode(bytes).map?.map(\.key) == ["id", "full_name", "note", "address", "earlier"])
            let short = try CBOR.encode(["address": ["number": 7, "street": "Kade", "more": [1]], "id": 9, "full_name": "x"])
            #expect(try Account.read(short.span) == Account(id: 9, name: "x", note: nil, address: address, earlier: []))
        }

        @Test func `the annotation derives only the formats it names`() throws {
            #expect(try text(Pin(code: 4)) == #"{"code":4}"#)
            #expect(try Pin.write(Pin(code: 4)) == [4])
        }
    }
#endif
