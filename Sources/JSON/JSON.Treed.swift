public import Coder

extension JSON {

    public protocol Treed: JSON.Coded {
        init(tree: JSON) throws(JSON.Error)

        func tree() throws(JSON.Error) -> JSON
    }
}

extension JSON.Treed {

    @inlinable
    public static var coder: Map<JSON, Self, JSON.Error>.Coder<JSON.Tree> {
        Map.Coder(
            upstream: JSON.Tree(),
            forward: { json throws(JSON.Error) in try Self(tree: json) },
            backward: { value throws(JSON.Error) in try value.tree() }
        )
    }
}
