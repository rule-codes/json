extension Swift.EncodingError {

    package static func invalid(_ value: Any, _ context: Context) -> Swift.EncodingError { .invalidValue(value, context) }
}

extension Swift.EncodingError.Context {

    internal var reason: Swift::String { underlyingError.map { "\($0)" } ?? debugDescription }
}
