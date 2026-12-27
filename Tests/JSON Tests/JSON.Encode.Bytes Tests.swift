import JSON
import Testing

@Suite struct `JSON.Encode.Bytes Tests` {

    static func bytes(_ text: String) -> JSON.Encode.Bytes {
        var bytes = JSON.Encode.Bytes()
        bytes.append(contentsOf: text.utf8)
        return bytes
    }

    @Test func `the bytes are a collection that is read, extended and replaced in part`() {
        var bytes = Self.bytes("abc")
        bytes.append(UInt8(ascii: "d"))
        #expect(bytes[bytes.startIndex] == UInt8(ascii: "a"))
        #expect(bytes[bytes.index(after: 2)] == UInt8(ascii: "d"))
        #expect(bytes.endIndex == 4)
        bytes.replaceSubrange(1..<4, with: "z".utf8)
        #expect(Array(bytes) == Array("az".utf8))
    }

    #if os(macOS) || os(Linux) || os(Windows)
        @Test(.timeLimit(.minutes(1)))
        func `a place past the end cannot be read, passed or replaced`() async {
            #expect(Self.bytes("ab")[1] == UInt8(ascii: "b"))
            await #expect(processExitsWith: .failure) { print(`JSON.Encode.Bytes Tests`.bytes("ab")[2]) }
            await #expect(processExitsWith: .failure) {
                var bytes = `JSON.Encode.Bytes Tests`.bytes("ab")
                bytes.replaceSubrange(2..<3, with: "z".utf8)
                print(bytes.endIndex)
            }
            await #expect(processExitsWith: .failure) { print(`JSON.Encode.Bytes Tests`.bytes("ab").index(after: .max)) }
        }
    #endif
}
