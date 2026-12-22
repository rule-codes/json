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

extension JSON.Located: Swift.Equatable {}
extension JSON.Located: Swift.Hashable {}
