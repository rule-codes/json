#if Macros
    extension Macro {
        static var piece: Int { 32 }

        static func shaping(of name: String, titled title: String, access: String, members: [(offset: Int, isRequired: Bool)]) -> String {
            let shapes = { (members: ArraySlice<(offset: Int, isRequired: Bool)>) in
                "[" + members.map { "member\($0.offset).shape(in: &trail, presence: .\($0.isRequired ? "required" : "optional"))" }.joined(separator: ", ") + "]"
            }
            var pieces: [ArraySlice<(offset: Int, isRequired: Bool)>] = []
            var rest = members[...]
            while !rest.isEmpty {
                pieces.append(rest.prefix(piece))
                rest = rest.dropFirst(piece)
            }
            let isLarge = members.count > piece
            let joined =
                isLarge
                ? """
                var shapes: [JSON::JSON.Shape.Member] = []
                \(pieces.indices.map { "shapes += self.shapes\($0)(in: &trail)" }.joined(separator: "\n        "))
                return shapes
                """
                : shapes(members[...])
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
                    trail.record(\(name).self, named: "\(title)") { \(members.isEmpty ? "_" : "trail") in \(joined) }
                }\(helpers)
                """
        }
    }
#endif
