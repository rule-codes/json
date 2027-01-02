import Byte
public import JSON

extension JSON {
    public enum Laws {}
}

extension JSON.Laws {

    public static func writes<Coding: JSON.Coding>(
        _ output: Coding.Output,
        alikeInTextAndTreeBy coding: Coding
    ) throws(JSON.Error) -> Bool {
        try JSON.parse(text(of: output, by: coding)) == coding.json(output)
    }

    public static func reads<Coding: JSON.Coding>(
        _ json: JSON,
        alikeInTextAndTreeBy coding: Coding
    ) -> Bool where Coding.Output: Equatable {
        answer { () throws(JSON.Error) in try coding.parse(json.serialize()) }
            == answer { () throws(JSON.Error) in try coding.parse(json: json) }
    }

    public static func restores<Coding: JSON.Coding>(
        _ output: Coding.Output,
        by coding: Coding
    ) throws(JSON.Error) -> Bool where Coding.Output: Equatable {
        let fromText = try coding.parse(text(of: output, by: coding))
        let fromTree = try coding.parse(json: coding.json(output))
        return fromText == output && fromTree == output
    }

    public static func describes<Coding: JSON.Coding>(
        _ output: Coding.Output,
        inTheShapeOf coding: Coding
    ) throws(JSON.Error) -> Bool {
        try coding.shape.admits(coding.json(output), naming: [:])
    }

    public static func names<Keying: JSON.Keying>(
        _ output: Keying.Output,
        by keying: Keying
    ) throws(JSON.Error) -> Bool where Keying.Output: Equatable {
        try keying.parse(name: keying.name(output)) == output
    }
}

extension JSON.Laws {

    public static func restores<Value: JSON.Coded & Equatable>(_ value: Value) throws(JSON.Error) -> Bool {
        let json = try value.json
        let fromTree = try Value(json: json)
        let fromText = try Value(jsonString: json.serialize())
        return fromTree == value && fromText == value
    }

    public static func trees<Value: JSON.Treed & Equatable>(_ value: Value) throws(JSON.Error) -> Bool {
        let tree = try value.tree()
        let read = try Value(tree: tree)
        let json = try value.json
        return read == value && json == tree
    }

    public static func counts<Value: JSON.Numeric>(_ value: Value) -> Bool {
        let coding = JSON.Number<Value>()
        guard let json = answer({ () throws(JSON.Error) in try coding.json(value) }) else { return value - value != .zero }
        let read = answer { () throws(JSON.Error) in try coding.parse(json: json) }
        return value - value == .zero && read == value && reads(json, alikeInTextAndTreeBy: coding)
            && Value.shape.admits(json, naming: [:])
    }
}

extension JSON.Laws {

    private static func text<Coding: JSON.Coding>(
        of output: Coding.Output,
        by coding: Coding
    ) throws(JSON.Error) -> Swift::String {
        var units: [Byte] = []
        try coding.serialize(output, into: &units)
        return Swift::String(decoding: units, as: UTF8.self)
    }

    private static func answer<Value>(_ read: () throws(JSON.Error) -> Value) -> Value? {
        do throws(JSON.Error) { return try read() } catch { return nil }
    }
}
