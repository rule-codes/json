extension JSON {
    @frozen public struct Path: Hashable, Sendable {
        public var steps: [Step]

        @inlinable
        public init(_ steps: [Step] = []) {
            self.steps = steps
        }
    }
}

extension JSON.Path: CustomStringConvertible {
    public var description: Swift::String {
        var text = ""
        for step in steps {
            switch step {
            case .member(let key): text += text.isEmpty ? key : ".\(key)"
            case .index(let index): text += "[\(index)]"
            }
        }
        return text
    }
}
