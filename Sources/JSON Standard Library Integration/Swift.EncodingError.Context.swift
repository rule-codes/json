extension Swift.EncodingError.Context {

    internal var reason: Swift::String { underlyingError.map { "\($0)" } ?? debugDescription }
}
