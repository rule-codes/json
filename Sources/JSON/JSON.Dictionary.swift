public import Byte
public import Coder

extension JSON {

    @frozen public struct Dictionary<Key: JSON.Keying, Value: JSON.Coding> where Key.Output: Hashable {
        public let key: Key
        public let value: Value

        @inlinable
        public init(key: Key, value: Value) {
            self.key = key
            self.value = value
        }
    }
}

extension JSON.Dictionary where Key == JSON.String {

    @inlinable
    public init(_ value: Value) {
        self.init(key: JSON.String(), value: value)
    }
}

extension JSON.Dictionary: Sendable where Key: Sendable, Value: Sendable {}

extension JSON.Dictionary: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = [Key.Output: Value.Output]
    public typealias Buffer = [Byte]
    public typealias Failure = JSON.Error

    @inlinable
    public var shape: JSON.Shape {
        var trail = JSON.Shape.Trail()
        return shape(in: &trail)
    }

    @inlinable
    public func shape(in trail: inout JSON.Shape.Trail) -> JSON.Shape { .dictionary(value.shape(in: &trail)) }

    @inlinable
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> [Key.Output: Value.Output] {
        var members: [Key.Output: Value.Output] = [:]
        var place = JSON.Span.Stream.Place.first
        while let name = try input.member(at: &place) {
            do throws(JSON.Error) {
                members[try key.parse(name: name)] = try value.parse(&input)
            } catch {
                throw JSON.Error(error, under: .member(name), at: input.position())
            }
        }
        return members
    }

    @inlinable
    public func parse(json: JSON) throws(JSON.Error) -> [Key.Output: Value.Output] {
        guard case .object(let object) = json.value else { throw .typeMismatch(expected: "object", got: json.typeName) }
        var members: [Key.Output: Value.Output] = [:]
        members.reserveCapacity(object.count)
        for (name, element) in object {
            do throws(JSON.Error) {
                members[try key.parse(name: name)] = try value.parse(json: JSON(element))
            } catch {
                throw JSON.Error(error, under: .member(name))
            }
        }
        return members
    }

    @inlinable
    public func serialize(_ output: borrowing [Key.Output: Value.Output], into buffer: inout [Byte]) throws(JSON.Error) {
        try JSON.Pairs(value).serialize(try named(output), into: &buffer)
    }

    @inlinable
    public func json(_ output: borrowing [Key.Output: Value.Output]) throws(JSON.Error) -> JSON {
        var members: [(key: Swift::String, value: IETF.RFC.`8259`.Value)] = []
        members.reserveCapacity(output.count)
        for (name, element) in copy output {
            let text = try key.name(name)
            do throws(JSON.Error) {
                members.append((key: text, value: try value.json(element).value))
            } catch {
                throw JSON.Error(error, under: .member(text))
            }
        }
        members.sort { $0.key.utf8.lexicographicallyPrecedes($1.key.utf8) }
        return JSON(.object(IETF.RFC.`8259`.Object(members)))
    }
}

extension JSON.Dictionary {

    @inlinable
    internal func named(_ output: borrowing [Key.Output: Value.Output]) throws(JSON.Error) -> [(Swift::String, Value.Output)] {
        var members: [(Swift::String, Value.Output)] = []
        members.reserveCapacity(output.count)
        for (name, element) in copy output {
            members.append((try key.name(name), element))
        }
        members.sort { $0.0.utf8.lexicographicallyPrecedes($1.0.utf8) }
        return members
    }
}

extension JSON.Dictionary: Swift.Equatable where Key: Swift.Equatable, Value: Swift.Equatable {}
extension JSON.Dictionary: Swift.Hashable where Key: Swift.Hashable, Value: Swift.Hashable {}
