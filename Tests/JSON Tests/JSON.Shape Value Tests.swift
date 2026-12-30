import JSON
import Testing

enum `JSON.Shape Value Tests` {}

extension `JSON.Shape Value Tests` {

    @Suite
    struct Test {
        @Test
        func `every integer width has the shape of an integer`() {
            #expect(Int8.shape == .integer)
            #expect(Int16.shape == .integer)
            #expect(Int128.shape == .integer)
            #expect(UInt8.shape == .integer)
            #expect(UInt16.shape == .integer)
            #expect(UInt128.shape == .integer)
        }

        @Test
        func `the narrow floating widths have the shape of a number`() {
            #expect(Float.shape == .number)
            #if !((os(macOS) || targetEnvironment(macCatalyst)) && arch(x86_64))
                #expect(Float16.shape == .number)
            #endif
        }

        @Test
        func `a container of counts has the shape of an array of integers`() {
            #expect(JSON.Contiguous(JSON.Count()).shape == .array(.integer))
            #expect(JSON.Inline<2, JSON.Count>(JSON.Count()).shape == .array(.integer))
            #expect(JSON.Range(JSON.Count()).shape == .array(.integer))
            #expect(JSON.Range<JSON.Count>.Upper(JSON.Count()).shape == .array(.integer))
        }
    }
}
