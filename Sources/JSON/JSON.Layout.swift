extension JSON {

    @frozen public enum Layout: Sendable, Hashable {
        case compacted

        case indented
    }
}
