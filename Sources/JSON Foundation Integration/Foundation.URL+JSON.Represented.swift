#if Foundation
    package import Foundation
    package import IETF_RFC_8259
    import JSON
    import JSON_Standard_Library_Integration

    extension Foundation.URL: JSON.Represented {

        package func represented(codingPath: [any CodingKey]) -> IETF.RFC.`8259`.Value {
            .string(absoluteString)
        }

        package static func represented(
            by value: IETF.RFC.`8259`.Value,
            codingPath: [any CodingKey]
        ) throws(Swift.DecodingError) -> Foundation.URL {
            let text = try Swift.String(represented: value, for: Self.self, codingPath: codingPath)
            guard let url = Foundation.URL(string: text) else {
                throw .dataCorrupted(.init(codingPath: codingPath, debugDescription: "Invalid URL string."))
            }
            return url
        }
    }
#endif
