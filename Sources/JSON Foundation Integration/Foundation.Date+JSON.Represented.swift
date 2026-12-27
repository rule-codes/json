#if Foundation
    package import Foundation
    package import IETF_RFC_8259
    package import JSON
    package import JSON_Standard_Library_Integration

    extension Foundation.Date: JSON.Represented {

        package func represented() throws(JSON.Unwritable) -> IETF.RFC.`8259`.Value {
            do throws(Swift.EncodingError) {
                return try JSON(encoding: timeIntervalSinceReferenceDate, form: .represented).value
            } catch {
                throw .thrown(error)
            }
        }

        package static func represented(by value: IETF.RFC.`8259`.Value) throws(JSON.Unreadable) -> Foundation.Date {
            guard case .number(let number) = value else {
                throw .mismatch(value.isNull ? Self.self : Swift.Double.self)
            }
            return Foundation.Date(timeIntervalSinceReferenceDate: number.double)
        }
    }
#endif
