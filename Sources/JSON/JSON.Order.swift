extension JSON {

    // UNFROZEN: a list of member orders; more may join it
    public enum Order: Sendable, Hashable {
        case preserved

        case sorted
    }
}
