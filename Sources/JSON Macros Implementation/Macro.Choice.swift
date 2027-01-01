#if Macros
    import Coder_Macro_Support
    import SwiftSyntax

    extension Macro {
        struct Choice {
            let name: String
            let title: String
            let access: String
            let record: Derivation.Record
            let cases: [(name: String, key: String, number: String?, parts: [Derivation.Part])]

            init(_ record: Derivation.Record, titled title: String) {
                self.name = record.name
                self.title = title
                self.access = record.access
                self.record = record
                self.cases = record.cases(in: "JSON::JSON.Format", coder: Self.coder)
            }
        }
    }

    extension Macro.Choice {
        private static func coder(for type: TypeSyntax, nulls: String) -> String {
            Macro.Member.coder(for: type, nulls: nulls == ".omitted" ? .omitted : .written)
        }

        var coder: String? {
            guard !cases.isEmpty else { return nil }
            return cases.allSatisfy(\.parts.isEmpty) ? names : union
        }

        private func list(_ elements: [String], separator: String = ", ") -> String { "[" + elements.joined(separator: separator) + "]" }

        private var names: String {
            """
            \(access)struct Coder: JSON::JSON.Keying {
                private var names: [Swift.String] { \(list(cases.map(\.key))) }

                \(access)init() {}

                \(access)var shape: JSON::JSON.Shape { .choice(names) }

                \(access)func name(_ output: borrowing \(name)) throws(JSON::JSON.Error) -> Swift.String {
                    switch copy output {
                    \(cases.map { "case .`\($0.name)`: \($0.key)" }.joined(separator: "\n        "))
                    }
                }

                \(access)func parse(name: Swift.String) throws(JSON::JSON.Error) -> \(name) {
                    \(cases.map { "if JSON::JSON.Format.matches(name, .init(\($0.key))) { return \(self.name).`\($0.name)` }" }.joined(separator: "\n        "))
                    throw .typeMismatch(expected: "one of \\(names)", got: "\\"\\(name)\\"")
                }

                \(access)func parse(_ input: inout JSON::JSON.Span.Stream) throws(JSON::JSON.Error) -> \(name) {
                    try parse(name: JSON::JSON.String().parse(&input))
                }

                \(access)func parse(json: JSON::JSON) throws(JSON::JSON.Error) -> \(name) {
                    try parse(name: JSON::JSON.String().parse(json: json))
                }

                \(access)func serialize(_ output: borrowing \(name), into buffer: inout [Swift.UInt8]) throws(JSON::JSON.Error) {
                    try JSON::JSON.String().serialize(name(output), into: &buffer)
                }

                \(access)func json(_ output: borrowing \(name)) throws(JSON::JSON.Error) -> JSON::JSON {
                    try JSON::JSON.String().json(name(output))
                }
            }
            """
        }

        private var union: String {
            let text = record.text(in: "JSON::JSON.Format", coder: Self.coder)
            let members = cases.filter { !$0.parts.isEmpty }.map { one in
                let shapes = one.parts.map { "\($0.member).shape(in: &trail, presence: .\($0.absent == nil ? "required" : "optional"))" }
                return "JSON::JSON.Shape.Member(key: \(one.key), shape: .object(\(list(shapes))), isRequired: true)"
            }
            return """
                \(access)struct Coder: JSON::JSON.Coding {
                    \(access)init() {}

                    \(access)var shape: JSON::JSON.Shape {
                        var trail = JSON::JSON.Shape.Trail()
                        return shape(in: &trail)
                    }

                    \(access)func shape(in trail: inout JSON::JSON.Shape.Trail) -> JSON::JSON.Shape {
                        trail.union(\(name).self, named: "\(title)", names: \(list(cases.filter(\.parts.isEmpty).map(\.key)))) { trail in
                            [
                                \(members.joined(separator: ",\n                "))
                            ]
                        }
                    }

                    \(access)func parse(_ input: inout JSON::JSON.Span.Stream) throws(JSON::JSON.Error) -> \(name) {
                        \(text.parse.replacing("\n", with: "\n        "))
                    }

                    \(access)func serialize(_ output: borrowing \(name), into buffer: inout [Swift.UInt8]) throws(JSON::JSON.Error) {
                        \(text.serialize.replacing("\n", with: "\n        "))
                    }
                }
                """
        }
    }
#endif
