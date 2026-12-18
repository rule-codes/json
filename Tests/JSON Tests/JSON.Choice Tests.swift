import Coder
import JSON
import Testing

enum `JSON.Choice Tests` {}

extension `JSON.Choice Tests` {
    enum Size: String, CaseIterable, Sendable {
        case small
        case large
    }
}

extension `JSON.Choice Tests`.Size: LosslessStringConvertible {
    init?(_ description: String) {
        self.init(rawValue: description)
    }

    var description: String { self.rawValue }
}

extension `JSON.Choice Tests` {

    @Suite
    struct Test {
        @Test
        func `A choice reads and writes a value by its raw string and names the values in its shape`() throws {
            let coder = JSON.Choice<Size>()
            #expect(try coder.parse(#""large""#) == .large)
            #expect(String(decoding: try coder.serialize(.small), as: UTF8.self) == #""small""#)
            #expect(coder.shape == .choice(["small", "large"]))
        }

        @Test
        func `A choice over some values refuses the others`() throws {
            let coder = JSON.Choice<Size>([.small])
            #expect(coder.shape == .choice(["small"]))
            #expect(throws: JSON.Error.self) { try coder.parse(#""large""#) }
        }

        @Test
        func `A mapped coder has the shape of the coder it maps`() {
            let coder = Map<String, Int, JSON.Error>.Coder(
                upstream: JSON.String(),
                forward: { text throws(JSON.Error) in text.count },
                backward: { count throws(JSON.Error) in String(repeating: "a", count: count) }
            )
            #expect(coder.shape == .string)
        }

        @Test
        func `A member's description is in its object's shape`() throws {
            let object = JSON.Object(
                JSON.Member("size", JSON.Choice<Size>(), absent: .small, description: "How large."),
                JSON.Member("name", JSON.String())
            )
            #expect(
                object.shape
                    == .object([
                        JSON.Shape.Member(key: "size", shape: .choice(["small", "large"]), isRequired: false, description: "How large."),
                        JSON.Shape.Member(key: "name", shape: .string, isRequired: true),
                    ])
            )
        }
    }
}
