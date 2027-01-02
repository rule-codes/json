import JSON
import Testing

@Suite struct `JSON.Range Tests` {

    @Test func `a range that runs backwards is an invalid value, not a value of another type`() throws {
        let range = JSON.Range(JSON.Number<Int>())
        #expect(try range.parse("[9,17]") == 9..<17)
        #expect(throws: JSON.Error.invalid(reason: "the lower bound 17 is above the upper bound 9")) {
            try range.parse("[17,9]")
        }
    }
}
