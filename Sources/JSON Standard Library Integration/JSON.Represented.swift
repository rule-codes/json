package import IETF_RFC_8259
package import JSON

extension JSON {

    package protocol Represented: Swift::Codable {

        func represented() throws(JSON.Unwritable) -> IETF.RFC.`8259`.Value

        static func represented(by value: IETF.RFC.`8259`.Value) throws(JSON.Unreadable) -> Self
    }
}
