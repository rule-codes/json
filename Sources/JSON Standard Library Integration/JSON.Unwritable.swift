package import JSON

extension JSON {

    package enum Unwritable: Swift::Error {
        case unrepresentable(Swift::String)
        case thrown(Swift::EncodingError)
    }
}
