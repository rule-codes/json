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
        var rest = bytes[...]
        while !rest.isEmpty {
            let whole = rest.prefix { $0 != Byte(0x0A) }
            rest = rest.dropFirst(whole.count).dropFirst()
            let line = whole.last == Byte(0x0D) ? whole.dropLast() : whole
            if !line.isEmpty { lines.append(line) }
        }
        return lines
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
