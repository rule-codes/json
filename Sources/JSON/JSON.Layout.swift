extension JSON {

    // UNFROZEN: a list of output layouts; more may join it
    public enum Layout: Sendable, Hashable {
        case compacted

        case indented
    }
}
