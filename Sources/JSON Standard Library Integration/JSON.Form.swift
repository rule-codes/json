package import JSON

extension JSON {

    package enum Form: Sendable {

        case codable

        case represented
    }
}

extension JSON.Form {

    internal static let ceiling: UInt8 = 128

    internal func refusal(level: UInt8) -> Swift::String? {
        guard self == .codable, level > Self.ceiling else { return nil }
        return "The value holds others more than \(Self.ceiling) levels deep."
    }
}
