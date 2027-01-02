#if Macros
    import Coder
    import Coder_Macros
    import Coder_Test_Support
    import IETF_RFC_8949
    import JSON
    import JSON_Macros
    import Testing

    #if IETF_RFC_3986 && IETF_RFC_4648 && IETF_RFC_9562 && Tagged && Text && Time
        import Byte
        import IETF_RFC_3986
        import IETF_RFC_4648
        import IETF_RFC_8949_IETF_RFC_3986
        import IETF_RFC_8949_IETF_RFC_4648
        import IETF_RFC_8949_IETF_RFC_9562
        import IETF_RFC_8949_Tagged
        import IETF_RFC_8949_Text
        import IETF_RFC_8949_Time
        import IETF_RFC_9562
        import JSON_IETF_RFC_3986
        import JSON_IETF_RFC_4648
        import JSON_IETF_RFC_9562
        import JSON_Tagged
        import JSON_Text
        import JSON_Time
        import Tagged
        import Text
        import Time
    #endif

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

    @Coded(CBOR.Format.self)
    private struct Article: CBOR.Coded, Coder::Coder.Article {
        @By(Coder.Description<UInt64>.self) @Also("id") var code: UInt64
        @By(Coder.Description<UInt64>.self) var codes: [UInt64]
        @By(Coder.Description<UInt64>.self) var previous: UInt64?
        @Absent var count: Int = 3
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
            try check(Coder::Coder.annotated(Article.self))
            try check(Coder::Coder.Sample([Step.first, .second]))
            try check(Coder::Coder.Sample([[Step.first: [1], .second: []]]))
        }

        #if IETF_RFC_3986 && IETF_RFC_4648 && IETF_RFC_9562 && Tagged && Text && Time
            @Test func `each type of another package is a member of one record, as JSON and as CBOR`() throws {
                let bytes = [[], [0], [251, 255, 254]].map { (octets: [UInt8]) in [Byte](bitPatterns: octets) }
                try check(
                    Coder::Coder.Samples(
                        Coder::Coder.Sample([try IETF.RFC.`3986`.URI("https://example.com/a?b=%20#c"), try IETF.RFC.`3986`.URI("urn:isbn:1")]),
                        Coder::Coder.Sample(bytes.map { IETF.RFC.`4648`.Base64.Bytes(bytes: $0) }),
                        Coder::Coder.Sample(bytes.map { IETF.RFC.`4648`.Base64.URL.Bytes(bytes: $0) }),
                        Coder::Coder.Sample(bytes.map { IETF.RFC.`4648`.Base64.URL.Unpadded(bytes: $0) }),
                        Coder::Coder.Sample([try IETF.RFC.`9562`.UUID("f81d4fae-7dec-11d0-a765-00a0c91e6bf6")]),
                        Coder::Coder.Sample([Tagged<Step, Int>(-7)]),
                        Coder::Coder.Sample([0, 42] as [Text.Line.Number]),
                        Coder::Coder.Sample([-1, 0, 1_766_102_400].map { Time.Instant(secondsSinceUnixEpoch: $0) })
                    )
                )
            }
        #endif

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
