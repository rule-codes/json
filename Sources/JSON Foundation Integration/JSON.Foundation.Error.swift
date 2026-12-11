public import JSON

extension JSON.Foundation {

    @frozen public enum Error: Swift.Error, Sendable, Hashable {

        case decoding

        case encoding
    }
}
