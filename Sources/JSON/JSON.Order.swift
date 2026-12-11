extension JSON {

    @frozen public enum Order: Sendable, Hashable {
        case preserved

        case sorted
    }
}
