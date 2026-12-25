#if Foundation
    package import Foundation
    package import IETF_RFC_8259
    import JSON
    import JSON_Standard_Library_Integration

    extension Foundation.Decimal: JSON.Represented {

        package func represented(
            codingPath: [any CodingKey]
        ) throws(Swift.EncodingError) -> IETF.RFC.`8259`.Value {
            guard
                let number = IETF.RFC.`8259`.Number.Original(utf8: description).flatMap(IETF.RFC.`8259`.Number.init)
            else {
                throw .invalidValue(
                    self,
                    .init(codingPath: codingPath, debugDescription: "JSON has no representation for the number \(self).")
                )
            }
            return .number(number)
        }

        package static func represented(
            by value: IETF.RFC.`8259`.Value,
            codingPath: [any CodingKey]
        ) throws(Swift.DecodingError) -> Foundation.Decimal {
            guard case .number(let number) = value else {
                throw .mismatch(Self.self, found: value, codingPath: codingPath)
            }
            guard let decimal = Foundation.Decimal(string: number.original.string), decimal.isFinite else {
                throw .dataCorrupted(
                    .init(codingPath: codingPath, debugDescription: "JSON number \(number) does not fit in Decimal.")
                )
            }
            return decimal
        }
    }
#endif
