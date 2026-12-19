public import Stream

extension JSON {

    public enum ND {}
}

extension JSON.ND {

    @inlinable
    public static func lines<Bytes: Swift.BidirectionalCollection<Byte>>(_ bytes: Bytes) -> [Bytes.SubSequence] {
        var breaks = 1
        for byte in bytes where byte == Byte(0x0A) { breaks += 1 }
        var lines: [Bytes.SubSequence] = []
        lines.reserveCapacity(breaks)
        var start = bytes.startIndex
        var index = bytes.startIndex
        while true {
            let atEnd = index == bytes.endIndex
            if atEnd || bytes[index] == Byte(0x0A) {
                var line = bytes[start..<index]
                if line.last == Byte(0x0D) { line = line.dropLast() }
                if !line.isEmpty { lines.append(line) }
                if atEnd { return lines }
                start = bytes.index(after: index)
            }
            index = bytes.index(after: index)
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
