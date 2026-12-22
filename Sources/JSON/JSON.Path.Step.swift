extension JSON.Path {
    @frozen public enum Step: Hashable {
        case member(Swift::String)
        case index(Int)
    }
}
