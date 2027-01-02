import JSON

extension JSON.Path {

    internal init(_ keys: [any CodingKey]) {
        self.init(
            keys.map { key in
                guard let index = (key as? JSON.Decoder.Key)?.intValue else { return .member(key.stringValue) }
                return .index(index)
            }
        )
    }
}
