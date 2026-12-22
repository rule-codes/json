public import JSON

extension JSON.Foundation {

    @frozen public enum Error: Swift.Error, Hashable {

        case decoding

        case encoding
    }
}
