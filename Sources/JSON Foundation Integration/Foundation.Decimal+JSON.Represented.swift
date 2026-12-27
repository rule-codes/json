#if Foundation
    package import Foundation
    package import IETF_RFC_8259
    package import JSON
    package import JSON_Standard_Library_Integration

    extension Foundation.Decimal: JSON.Represented {

        package func represented() throws(JSON.Unwritable) -> IETF.RFC.`8259`.Value {
            guard
                let number = IETF.RFC.`8259`.Number.Original(utf8: description).flatMap(IETF.RFC.`8259`.Number.init)
            else {
                throw .unrepresentable("JSON has no representation for the number \(self).")
            }
            return .number(number)
        }

        package static func represented(by value: IETF.RFC.`8259`.Value) throws(JSON.Unreadable) -> Foundation.Decimal {
            guard case .number(let number) = value else {
                throw .mismatch(Self.self)
            }
            guard let decimal = Foundation.Decimal(string: number.original.string), decimal.isFinite else {
                throw .corrupt("JSON number \(number) does not fit in Decimal.")
            }
            return decimal
        }
    }
#endif
