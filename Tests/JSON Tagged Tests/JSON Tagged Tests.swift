#if Tagged
    import Coder_Macros
    import JSON
    import JSON_Macros
    import JSON_Tagged
    import Tagged
    import Testing

    enum `JSON Tagged Tests` {}

    extension `JSON Tagged Tests` {
        @Coded(keys: .snake, nulls: .omitted)
        struct Session: Equatable, Sendable {
            typealias ID = Tagged<Session, String>

            enum Mode: String, JSON.Coded, Sendable {
                case payment
                case setup
                case subscription
            }

            enum Status: String, JSON.Coded, Sendable {
                case open
                case complete
                case expired
            }

            var id: ID
            var object: String
            var amountTotal: Int64?
            var cancelURL: String?
            var created: Int64
            var customerEmail: String?
            var livemode: Bool
            var metadata: [String: String]
            var mode: Mode
            var status: Status?
            var successURL: String
            @Named("url") var link: String?
        }

        @Suite
        struct Test {
            @Test
            func `A tagged value, an enum by its raw value and a dictionary give the shape of what they are written as`() {
                guard case .object(let members) = Session.coder.shape else {
                    Issue.record("a record's shape is an object")
                    return
                }
                let shapes = Dictionary(uniqueKeysWithValues: members.map { ($0.key, $0) })
                #expect(shapes["id"] == .init(key: "id", shape: .string, isRequired: true))
                #expect(shapes["mode"] == .init(key: "mode", shape: .string, isRequired: true))
                #expect(shapes["status"] == .init(key: "status", shape: .optional(.string), isRequired: false))
                #expect(shapes["metadata"] == .init(key: "metadata", shape: .dictionary(.string), isRequired: true))
                #expect(shapes["url"] == .init(key: "url", shape: .optional(.string), isRequired: false))
            }

            static let stripe = #"""
                {
                  "id": "cs_test_a1b2c3",
                  "object": "checkout.session",
                  "after_expiration": null,
                  "amount_total": 2000,
                  "cancel_url": null,
                  "created": 1765363200,
                  "currency": "eur",
                  "customer_details": {"email": "ada@example.com", "name": null},
                  "customer_email": null,
                  "livemode": false,
                  "metadata": {"order": "42", "channel": "web"},
                  "mode": "payment",
                  "payment_method_types": ["card"],
                  "status": "open",
                  "success_url": "https://example.com/success",
                  "url": "https://checkout.stripe.com/c/pay/cs_test_a1b2c3"
                }
                """#

            static let session = Session(
                id: Session.ID("cs_test_a1b2c3"),
                object: "checkout.session",
                amountTotal: 2000,
                cancelURL: nil,
                created: 1_765_363_200,
                customerEmail: nil,
                livemode: false,
                metadata: ["order": "42", "channel": "web"],
                mode: .payment,
                status: .open,
                successURL: "https://example.com/success",
                link: "https://checkout.stripe.com/c/pay/cs_test_a1b2c3"
            )

            @Test
            func `A Checkout Session reads from Stripe's JSON`() throws {
                #expect(try Session.coder.parse(Self.stripe) == Self.session)
            }

            @Test
            func `A Checkout Session writes snake case keys, sorted metadata and no nulls, and reads back`() throws {
                let text = String(decoding: try Session.coder.serialize(Self.session), as: UTF8.self)
                #expect(
                    text
                        == #"{"id":"cs_test_a1b2c3","object":"checkout.session","amount_total":2000,"created":1765363200,"livemode":false,"metadata":{"channel":"web","order":"42"},"mode":"payment","status":"open","success_url":"https://example.com/success","url":"https://checkout.stripe.com/c/pay/cs_test_a1b2c3"}"#
                )
                #expect(try Session.coder.parse(text) == Self.session)
            }

            @Test
            func `A status Stripe adds later is refused as a type mismatch`() {
                #expect(throws: JSON.Error.typeMismatch(expected: "Status", got: "pending")) {
                    _ = try Session.Status.coder.parse(#""pending""#)
                }
            }

            @Test
            func `A Tagged value is its underlying value`() throws {
                #expect(try Session.ID.coder.parse(#""cs_1""#) == Session.ID("cs_1"))
                #expect(String(decoding: try Session.ID.coder.serialize(Session.ID("cs_1")), as: UTF8.self) == #""cs_1""#)
            }
        }
    }
#endif
