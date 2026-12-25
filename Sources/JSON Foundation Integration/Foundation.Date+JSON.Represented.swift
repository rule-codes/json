#if Foundation
    package import Foundation
    package import IETF_RFC_8259
    import JSON
    import JSON_Standard_Library_Integration

    extension Foundation.Date: JSON.Represented {

        package func represented(
            codingPath: [any CodingKey]
        ) throws(Swift.EncodingError) -> IETF.RFC.`8259`.Value {
            try JSON(encoding: timeIntervalSinceReferenceDate, form: .represented).value
        }

        package static func represented(
            by value: IETF.RFC.`8259`.Value,
            codingPath: [any CodingKey]
        ) throws(Swift.DecodingError) -> Foundation.Date {
            guard case .number(let number) = value else {
                throw .mismatch(value.isNull ? Self.self : Swift.Double.self, found: value, codingPath: codingPath)
            }
            guard number.double.isFinite else {
                throw .dataCorrupted(
                    .init(codingPath: codingPath, debugDescription: "JSON number \(number) does not fit in Date.")
                )
            }
            return Foundation.Date(timeIntervalSinceReferenceDate: number.double)
        }
    }
#endif
