extension Swift.DecodingError.Context {

    internal var reason: Swift::String { underlyingError.map { "\($0)" } ?? debugDescription }
}
