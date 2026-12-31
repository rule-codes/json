extension JSON.Shape.Member {

    @frozen
    public enum Presence: Sendable, Hashable {
        case required
        case optional
    }
}
