import IETF_RFC_8259

extension JSON {
    // UNFROZEN: parse options; the depth is the first, more will join it
    public struct Located: Sendable {

        public let depth: Cardinal

        @usableFromInline
        internal init(depth: Cardinal) {
            self.depth = depth
        }
    }
}

extension JSON.Located {
    @available(*, deprecated, renamed: "depth")
    public var maxDepth: Cardinal { depth }
}
