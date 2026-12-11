extension JSON.Path {
    @frozen public enum Step: Hashable, Sendable {
        case member(Swift::String)
        case index(Int)
    }
}
