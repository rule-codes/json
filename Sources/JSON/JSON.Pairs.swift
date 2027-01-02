public import ASCII
public import Byte
public import Coder
public import IETF_RFC_8259

extension JSON {

    @frozen public struct Pairs<Key: JSON.Keying, Value: JSON.Coding> {
        public let key: Key
        public let value: Value

        @inlinable
        public init(key: Key, value: Value) {
            self.key = key
            self.value = value
        }
    }
}

extension JSON.Pairs where Key == JSON.String {

    @inlinable
    public init(_ value: Value) {
        self.init(key: JSON.String(), value: value)
    }
}

extension JSON.Pairs: Sendable where Key: Sendable, Value: Sendable {}

extension JSON.Pairs: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = [(Key.Output, Value.Output)]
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
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> [(Key.Output, Value.Output)] {
        var pairs: [(Key.Output, Value.Output)] = []
        var place = JSON.Span.Stream.Place.first
        while let name = try input.member(at: &place) {
            if pairs.isEmpty { pairs.reserveCapacity(4) }
            do throws(JSON.Error) {
                pairs.append((try key.parse(name: name), try value.parse(&input)))
            } catch {
                throw JSON.Error(error, under: .member(name), at: input.position())
            }
        }
        return pairs
    }

    @inlinable
    public func parse(json: JSON) throws(JSON.Error) -> [(Key.Output, Value.Output)] {
        guard case .object(let object) = json.value else { throw .typeMismatch(expected: "object", got: json.typeName) }
        var pairs: [(Key.Output, Value.Output)] = []
        pairs.reserveCapacity(object.count)
        for (name, element) in object {
            do throws(JSON.Error) {
                pairs.append((try key.parse(name: name), try value.parse(json: JSON(element))))
            } catch {
                throw JSON.Error(error, under: .member(name))
            }
        }
        return pairs
    }

    @inlinable
    public func serialize(_ output: borrowing [(Key.Output, Value.Output)], into buffer: inout [Byte]) throws(JSON.Error) {
        var separator = ASCII.Code.leftBrace.byte
        for (name, element) in copy output {
            let text = try key.name(name)
            buffer.append(separator)
            separator = ASCII.Code.comma.byte
            JSON.Encode.encode(.string(text), into: &buffer)
            buffer.append(ASCII.Code.colon.byte)
            do throws(JSON.Error) {
                try value.serialize(element, into: &buffer)
            } catch {
                throw JSON.Error(error, under: .member(text))
            }
        }
        if separator == ASCII.Code.leftBrace.byte { buffer.append(separator) }
        buffer.append(ASCII.Code.rightBrace.byte)
    }

    @inlinable
    public func json(_ output: borrowing [(Key.Output, Value.Output)]) throws(JSON.Error) -> JSON {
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
        return JSON(.object(IETF.RFC.`8259`.Object(members)))
    }
}

extension JSON.Pairs: Swift.Equatable where Key: Swift.Equatable, Value: Swift.Equatable {}
extension JSON.Pairs: Swift.Hashable where Key: Swift.Hashable, Value: Swift.Hashable {}
