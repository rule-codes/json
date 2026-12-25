#if Foundation
    public import JSON

    extension JSON.Foundation {

        @frozen public enum Error: Swift.Error {

            case decoding(Swift.DecodingError)

            case encoding(Swift.EncodingError)
        }
    }
#endif
