#if Macros
    extension Macro {
        static var piece: Int { 32 }

        static func shaping(of name: String, titled title: String, access: String, offsets: [Int]) -> String {
            let shapes = { (offsets: ArraySlice<Int>) in
                "[" + offsets.map { "member\($0).shape(in: &trail)" }.joined(separator: ", ") + "]"
            }
            var pieces: [ArraySlice<Int>] = []
            var rest = offsets[...]
            while !rest.isEmpty {
                pieces.append(rest.prefix(piece))
                rest = rest.dropFirst(piece)
            }
            let isLarge = offsets.count > piece
            let joined =
                isLarge
                ? """
                var shapes: [JSON::JSON.Shape.Member] = []
                \(pieces.indices.map { "shapes += self.shapes\($0)(in: &trail)" }.joined(separator: "\n        "))
                return shapes
                """
                : shapes(offsets[...])
            let helpers =
                isLarge
                ? pieces.enumerated().map { index, piece in
                    """
                    private func shapes\(index)(in trail: inout JSON::JSON.Shape.Trail) -> [JSON::JSON.Shape.Member] {
                        \(shapes(piece))
                    }
                    """
                }.map { "\n\n" + $0 }.joined()
                : ""
            return """
                \(access)func shape(in trail: inout JSON::JSON.Shape.Trail) -> JSON::JSON.Shape {
                    trail.record(\(name).self, named: "\(title)") { \(offsets.isEmpty ? "_" : "trail") in \(joined) }
                }\(helpers)
                """
        }

        static func splitParsing(
            of name: String,
            access: String,
            offsets: [Int],
            slots: String,
            unmatched: String,
            construction: String
        ) -> String {
            let reads = offsets.map { "if try member\($0).read(key, from: &input, into: &slots.output\($0)) { return true }" }
            let resolves = offsets.map { "slots.output\($0) = try member\($0).resolve(slots.output\($0), at: input)" }
            return """
                private struct _Slots {
                    \(slots)
                }

                @inline(never)
                private func read(_ key: Swift.String, from input: inout JSON::JSON.Span.Stream, into slots: inout _Slots) throws(JSON::JSON.Error) -> Swift.Bool {
                    \(reads.joined(separator: "\n    "))
                    return false
                }

                @inline(never)
                private func resolve(_ slots: inout _Slots, at input: borrowing JSON::JSON.Span.Stream) throws(JSON::JSON.Error) {
                    \(resolves.joined(separator: "\n    "))
                }

                @inline(never)
                private func record(_ slots: consuming _Slots) -> \(name) {
                    return \(construction)
                }

                \(access)func parse(_ input: inout JSON::JSON.Span.Stream) throws(JSON::JSON.Error) -> \(name) {
                    var slots = _Slots()
                    var place = JSON::JSON.Span.Stream.Place.first
                    while let key = try input.member(at: &place) {
                        if try read(key, from: &input, into: &slots) { continue }
                        \(unmatched)
                    }
                    try resolve(&slots, at: input)
                    return record(slots)
                }
                """
        }
    }
#endif
