extension Swift.DecodingError {

    package static func corrupt(_ context: Context) -> Swift.DecodingError { .dataCorrupted(context) }

    package static func missing(_ type: Any.Type, _ context: Context) -> Swift.DecodingError { .valueNotFound(type, context) }

    package static func missing(key: some CodingKey, _ context: Context) -> Swift.DecodingError { .keyNotFound(key, context) }

    package static func mismatch(_ type: Any.Type, _ context: Context) -> Swift.DecodingError { .typeMismatch(type, context) }
}
