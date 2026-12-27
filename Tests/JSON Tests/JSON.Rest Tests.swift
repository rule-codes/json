#if Macros
    import Coder_Macros
    import JSON
    import JSON_Macros
    import Testing

    enum `JSON.Rest Tests` {}

    extension `JSON.Rest Tests` {
        @Coded
        struct Permissions: Equatable, Sendable {
            var issues: String
            @Rest var additional: [String: String]
        }
    }

    extension `JSON.Rest Tests` {
        @Suite
        struct `A record with a member for the rest` {
            @Test func `keeps each key no property reads, and writes it back`() throws {
                let permissions = try Permissions.coder.parse(#"{"checks":"read","issues":"write","actions":"admin"}"#)
                #expect(permissions.issues == "write")
                #expect(permissions.additional == ["actions": "admin", "checks": "read"])
                var bytes: [UInt8] = []
                try Permissions.coder.serialize(permissions, into: &bytes)
                let text = String(decoding: bytes, as: UTF8.self)
                #expect(text == #"{"issues":"write","actions":"admin","checks":"read"}"#)
                #expect(try Permissions.coder.parse(text) == permissions)
                #expect(try Permissions(json: permissions.json) == permissions)
            }

            @Test func `writes a key of a property once, with the property's value`() throws {
                var permissions = try Permissions.coder.parse(#"{"issues":"write"}"#)
                permissions.additional["issues"] = "read"
                var bytes: [UInt8] = []
                try Permissions.coder.serialize(permissions, into: &bytes)
                #expect(String(decoding: bytes, as: UTF8.self) == #"{"issues":"write"}"#)
            }

            @Test func `refuses a further member of the wrong kind, naming it`() {
                #expect {
                    try Permissions.coder.parse(#"{"issues":"write","actions":1}"#)
                } throws: {
                    "\($0)".contains("actions")
                }
            }
        }
    }
#endif
