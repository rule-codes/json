extension Swift.DecodingError {

    package static func corrupt(_ context: Context) -> Swift.DecodingError { .dataCorrupted(context) }

    package static func missing(_ type: Any.Type, _ context: Context) -> Swift.DecodingError { .valueNotFound(type, context) }

    package static func missing(key: some CodingKey, _ context: Context) -> Swift.DecodingError { .keyNotFound(key, context) }

    package static func mismatch(_ type: Any.Type, _ context: Context) -> Swift.DecodingError { .typeMismatch(type, context) }
}

extension Swift.DecodingError {

    internal var codingPath: [any CodingKey] {
        switch self {
        case .typeMismatch(_, let context), .valueNotFound(_, let context), .keyNotFound(_, let context), .dataCorrupted(let context): context.codingPath
        @unknown default: []
        }
    }
}

extension Swift.DecodingError.Context {

    internal var reason: Swift::String { underlyingError.map { "\($0)" } ?? debugDescription }
}
