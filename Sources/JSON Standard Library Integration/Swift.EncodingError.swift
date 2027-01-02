extension Swift.EncodingError {

    package static func invalid(_ value: Any, _ context: Context) -> Swift.EncodingError { .invalidValue(value, context) }
}
