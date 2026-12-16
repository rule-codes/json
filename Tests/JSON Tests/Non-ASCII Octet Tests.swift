import Testing

@testable import JSON

extension `JSON Tests` {
    @Suite
    struct `Non-ASCII Octet` {

        private static let inputs: [[UInt8]] = {
            var inputs: [[UInt8]] = []
            for octet: UInt8 in [0x80, 0xFF] {
                inputs.append([octet])
                inputs.append([0x5B, octet])
                inputs.append([0x5B, 0x31, octet])
                inputs.append([0x7B, octet])
                inputs.append([0x7B, 0x22, 0x61, 0x22, octet])
                inputs.append([0x7B, 0x22, 0x61, 0x22, 0x3A, 0x31, octet])
                inputs.append([0x6E, octet])
                inputs.append([0x22, 0x5C, octet])
                inputs.append([0x22, 0x5C, 0x75, octet])
                inputs.append([0x22, 0x5C, 0x75, 0x30, 0x30, 0x30, 0x30, 0x5C, octet])
                inputs.append([0x2D, octet])
                inputs.append([0x31, 0x2E, octet])
                inputs.append([0x31, 0x65, octet])
                inputs.append([0x31, 0x65, 0x2B, octet])
            }
            return inputs
        }()

        @Test(arguments: inputs)
        func `An octet of 0x80 or more is an error, never a trap`(_ input: [UInt8]) {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse(input.map(Byte.init(bitPattern:)))
            }
        }

        @Test
        func `A non-ASCII octet where a value starts is an unexpected token`() {
            do throws(IETF.RFC.`8259`.Error) {
                _ = try JSON.Decode.parse([Byte(bitPattern: 0xFF)])
                Issue.record("Expected parse error")
            } catch {
                guard case .unexpectedToken = error else {
                    Issue.record("Expected unexpectedToken, got \(error)")
                    return
                }
            }
        }

        @Test
        func `Non-ASCII text inside a string is kept`() throws {
            let value = try JSON.Decode.parse("\"é\"")
            #expect(value == .string("é"))
        }
    }
}
