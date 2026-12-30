import Byte
import JSON
import Testing

@Suite
struct `JSON.Coding Tests` {

    @Test
    func `a coder gives the bytes it writes`() throws {
        #expect(try JSON.Array(JSON.String()).serialize(["é", "\""]) == [Byte](utf8: #"["é","\""]"#))
    }

    @Test
    func `a value the coder refuses gives no bytes`() {
        #expect(throws: JSON.Error.self) { try JSON.Number<Double>().serialize(.infinity) }
    }
}
