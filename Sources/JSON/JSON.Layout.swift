extension JSON {

    /// The whitespace of serialized JSON text.
    public enum Layout: Sendable, Hashable {
        /// No whitespace between tokens.
        case compacted

        /// Each member and element on its own line, indented by its depth.
        case indented
    }
}
