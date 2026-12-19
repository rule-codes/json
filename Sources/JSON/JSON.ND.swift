public import Stream

extension JSON {

    public enum ND {}
}

extension JSON.ND {

    public static func lines<Bytes: Swift.BidirectionalCollection<Byte>>(_ bytes: Bytes) -> [Bytes.SubSequence] {
        bytes.split(maxSplits: .max, omittingEmptySubsequences: true, whereSeparator: { $0 == Byte(0x0A) }).compactMap { line in
            let trimmed: Bytes.SubSequence = line.last == Byte(0x0D) ? line.dropLast() : line
            return trimmed.isEmpty ? nil : trimmed
        }
    }
}

extension JSON.ND {

    public static let decoder = Stream.Lines<JSON, JSON.Error> { (line: Swift.Span<Byte>) throws(JSON.Error) -> JSON in
        do throws(IETF.RFC.`8259`.Error) {
            return JSON(try JSON.Decode.Implementation.parse(line, depth: 512))
        } catch {
            throw JSON.Error(error)
        }
    }
}
