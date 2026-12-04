import RFC_8259

extension JSON {
    public struct Prepared: Sendable {

        public let maxDepth: Cardinal

        @usableFromInline
        internal init(maxDepth: Cardinal) {
            self.maxDepth = maxDepth
        }
    }
}
