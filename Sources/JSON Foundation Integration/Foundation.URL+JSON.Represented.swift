#if Foundation
    package import Foundation
    package import IETF_RFC_8259
    package import JSON
    package import JSON_Standard_Library_Integration

    extension Foundation.URL: JSON.Represented {

        package func represented() -> IETF.RFC.`8259`.Value {
            .string(absoluteString)
        }

        package static func represented(by value: IETF.RFC.`8259`.Value) throws(JSON.Unreadable) -> Foundation.URL {
            let text = try Swift.String(represented: value, for: Self.self)
            guard let url = Foundation.URL(string: text) else {
                throw .corrupt("Invalid URL string.")
            }
            return url
        }
    }
#endif
