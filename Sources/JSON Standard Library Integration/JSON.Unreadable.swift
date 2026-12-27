package import JSON

extension JSON {

    package enum Unreadable: Swift::Error {
        case mismatch(Any.Type)
        case corrupt(Swift::String)
    }
}
