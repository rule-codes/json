import JSON
import Testing

@Suite struct `JSON.Treed Tests` {
    @Test
    func `A treed value reads either shape from the tree and writes it back`() throws {
        for text in [#""first""#, "7"] {
            let page = try Page(jsonString: text)
            #expect(try page.json.serialize() == text)
        }
        #expect(try Page(jsonString: "7") == .number(7))
        #expect(Page.shape == .any)
    }

    @Test
    func `A treed value refuses what neither shape reads`() {
        #expect(throws: JSON.Error.self) { try Page(jsonString: "true") }
    }
}

extension `JSON.Treed Tests` {
    enum Page: Equatable, Sendable {
        case text(String)
        case number(Int)
    }
}

extension `JSON.Treed Tests`.Page: JSON.Treed {
    init(tree: JSON) throws(JSON.Error) {
        self = tree.isString ? .text(try .init(json: tree)) : .number(try .init(json: tree))
    }

    func tree() throws(JSON.Error) -> JSON {
        switch self {
        case .text(let text): try text.json
        case .number(let number): try number.json
        }
    }
}
