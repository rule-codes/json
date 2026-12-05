extension JSON {

    /// The order serialized JSON text gives the members of each object.
    public enum Order: Sendable, Hashable {
        /// The order the object holds them in.
        case preserved

        /// Sorted by key.
        case sorted
    }
}
