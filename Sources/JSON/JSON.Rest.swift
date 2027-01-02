public import ASCII
public import Byte
public import Coder
public import IETF_RFC_8259

extension JSON {

    @frozen public struct Rest<Value: JSON.Coding> {
        public let value: Value

        @inlinable
        public init(_ value: Value) {
            self.value = value
        }
    }
}

extension JSON.Rest: Sendable where Value: Sendable {}

extension JSON.Rest {

    @inlinable
    public func read(
        _ key: Swift::String,
        from input: inout JSON.Span.Stream,
        into members: inout [Swift::String: Value.Output]
    ) throws(JSON.Error) {
        do throws(JSON.Error) {
            members[key] = try value.parse(&input)
        } catch {
            throw JSON.Error(error, under: .member(key), at: input.position())
        }
    }

    @inlinable
    public func write(
        _ output: borrowing [Swift::String: Value.Output],
        into buffer: inout [Byte],
        separator: inout Byte,
        except named: [Swift::String]
    ) throws(JSON.Error) {
        for (key, element) in Self.sorted(output, except: named) {
            buffer.append(separator)
            separator = ASCII.Code.comma.byte
            JSON.Encode.encode(.string(key), into: &buffer)
            buffer.append(ASCII.Code.colon.byte)
            do throws(JSON.Error) {
                try value.serialize(element, into: &buffer)
            } catch {
                throw JSON.Error(error, under: .member(key))
            }
        }
    }

    @inlinable
    public func write(
        _ output: borrowing [Swift::String: Value.Output],
        into members: inout [(Swift::String, JSON)],
        except named: [Swift::String]
    ) throws(JSON.Error) {
        for (key, element) in Self.sorted(output, except: named) {
            do throws(JSON.Error) {
                members.append((key, try value.json(element)))
            } catch {
                throw JSON.Error(error, under: .member(key))
            }
        }
    }

    @inlinable
    internal static func sorted(
        _ output: borrowing [Swift::String: Value.Output],
        except named: [Swift::String]
    ) -> [(Swift::String, Value.Output)] {
        var members: [(Swift::String, Value.Output)] = []
        for (key, element) in copy output {
            let name = IETF.RFC.`8259`.Object.Name(key)
            guard !named.contains(where: { IETF.RFC.`8259`.Object.Name($0) == name }) else { continue }
            if members.isEmpty { members.reserveCapacity(output.count) }
            members.append((key, element))
        }
        members.sort { $0.0.utf8.lexicographicallyPrecedes($1.0.utf8) }
        return members
    }
}

extension JSON.Rest: Swift.Equatable where Value: Swift.Equatable {}
extension JSON.Rest: Swift.Hashable where Value: Swift.Hashable {}
