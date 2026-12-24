import IETF_RFC_8259
import JSON

extension JSON.Encoder.Node {
    internal final class Members {
        internal var nodes: [(key: Swift::String, node: JSON.Encoder.Node)] = []
    }
}

extension JSON.Encoder.Node.Members {
    internal func node(for key: Swift::String) -> JSON.Encoder.Node {
        if let existing = nodes.first(where: { IETF.RFC.`8259`.Object.Name($0.key) == IETF.RFC.`8259`.Object.Name(key) }) {
            return existing.node
        }
        let node = JSON.Encoder.Node()
        nodes.append((key, node))
        return node
    }
}
