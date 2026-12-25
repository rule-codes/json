#if Foundation
    public import Coder
    public import Foundation
    public import JSON

    extension JSON.Foundation {

        // UNFROZEN: the coding strategies may become fields
        public struct Coder<Value: Swift.Codable>: Sendable {

            @inlinable
            public init(_ type: Value.Type = Value.self) {}
        }
    }

    extension JSON.Foundation.Coder: Coder::Coding {

        public typealias Input = Data
        public typealias Buffer = Data
        public typealias Output = Value
        public typealias Failure = JSON.Foundation.Error

        public func parse(_ input: inout Data) throws(Failure) -> Value {
            do throws(Swift.DecodingError) {
                let value = try JSON.Foundation.decode(Value.self, from: input)
                input.removeAll(keepingCapacity: false)
                return value
            } catch {
                throw .decoding(error)
            }
        }

        public func serialize(_ output: Value, into buffer: inout Data) throws(Failure) {
            do throws(Swift.EncodingError) {
                buffer.append(try JSON.Foundation.encode(output))
            } catch {
                throw .encoding(error)
            }
        }
    }

    extension JSON.Foundation.Coder: Swift.Equatable where Value: Swift.Equatable {}
    extension JSON.Foundation.Coder: Swift.Hashable where Value: Swift.Hashable {}
#endif
