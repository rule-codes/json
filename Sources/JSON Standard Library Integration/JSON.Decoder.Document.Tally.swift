import Cardinal
import JSON

extension JSON.Decoder.Document {

    internal final class Tally {

        internal fileprivate(set) var built: Cardinal = .zero

        internal init() {}
    }
}

extension JSON.Decoder.Document.Tally {

    internal func add(_ count: Cardinal) {
        built = built.add.saturating(count)
    }
}
