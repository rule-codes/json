import IETF_RFC_8259

extension JSON {
    @frozen public struct Prepared: Sendable {

        public let depth: Cardinal

        @usableFromInline
        internal init(depth: Cardinal) {
            self.depth = depth
        }
    }
}

extension JSON.Prepared {
    @available(*, deprecated, renamed: "depth")
    public var maxDepth: Cardinal { depth }
}
