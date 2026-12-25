#if Foundation
    import Byte
    package import Foundation
    import IETF_RFC_4648
    package import IETF_RFC_8259
    import JSON
    import JSON_Standard_Library_Integration

    extension Foundation.Data: JSON.Represented {

        package func represented(codingPath: [any CodingKey]) -> IETF.RFC.`8259`.Value {
            var text = ""
            IETF.RFC.`4648`.Base64.encode(map(Byte.init(bitPattern:)), into: &text)
            return .string(text)
        }

        package static func represented(
            by value: IETF.RFC.`8259`.Value,
            codingPath: [any CodingKey]
        ) throws(Swift.DecodingError) -> Foundation.Data {
            let text = try Swift.String(represented: value, for: Self.self, codingPath: codingPath)
            let strictness = IETF.RFC.`4648`.Strictness(rejectWhitespace: true, rejectNonzeroTrailingBits: false)
            guard let bytes = IETF.RFC.`4648`.Base64.decode(text, strictness: strictness) else {
                throw .dataCorrupted(.init(codingPath: codingPath, debugDescription: "Encountered Data is not valid Base64."))
            }
            return Foundation.Data(bytes.map(\.bitPattern))
        }
    }
#endif
