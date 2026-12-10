extension JSON.Shape {

    @frozen
    public struct Member: Sendable, Hashable {
        public var key: Swift::String
        public var shape: JSON.Shape
        public var isRequired: Swift::Bool

        @inlinable
        public init(key: Swift::String, shape: JSON.Shape, isRequired: Swift::Bool) {
            self.key = key
            self.shape = shape
            self.isRequired = isRequired
        }
    }
}
