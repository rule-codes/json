extension JSON.Shape.Member {

    @frozen
    public enum Presence: Hashable {
        case required
        case optional
    }
}
