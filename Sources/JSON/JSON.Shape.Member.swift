extension JSON.Shape {

    // UNFROZEN: a schema member may gain fields, such as a default or a description
    public struct Member: Sendable, Hashable {
        public var key: Swift::String
        public var shape: JSON.Shape
        public var isRequired: Swift::Bool
        public var description: Swift::String?

        @inlinable
        public init(key: Swift::String, shape: JSON.Shape, isRequired: Swift::Bool, description: Swift::String? = nil) {
            self.key = key
            self.shape = shape
            self.isRequired = isRequired
            self.description = description
        }
    }
}
