public import Byte
import IETF_RFC_8259
public import JSON

extension JSON {

    @frozen public struct Conformance<Value: Swift.Codable>: Sendable {

        @inlinable
        public init() {}
    }
}

extension JSON.Conformance: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = Value
    public typealias Buffer = [Byte]
    public typealias Failure = JSON.Error

    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Value {
        let level = UInt8(clamping: input.depth)
        let (bytes, start) = try input.text()
        let document = JSON.Decoder.Document(bytes: bytes, start: 0, end: UInt64(clamping: bytes.count), tally: nil)
        let decoder = JSON.Decoder(source: .text(document), codingPath: [], form: .codable, level: level)
        do throws(DecodingError) {
            return try decoder.decoded(Value.self)
        } catch {
            let (place, failure) = decoder.failure(error, decoding: Value.self)
            throw .at(JSON.Path(error.codingPath), position: input.position(at: start &+ place), failure)
        }
    }

    public func parse(json: JSON) throws(JSON.Error) -> Value {
        let decoder = JSON.Decoder(source: .value(json.value), codingPath: [], form: .codable, level: 0)
        do throws(DecodingError) {
            return try decoder.decoded(Value.self)
        } catch {
            throw .at(JSON.Path(error.codingPath), position: nil, decoder.failure(error, decoding: Value.self).failure)
        }
    }

    public func serialize(_ output: borrowing Value, into buffer: inout [Byte]) throws(JSON.Error) {
        JSON.Encode.encode(try json(output).value, into: &buffer)
    }

    public func json(_ output: borrowing Value) throws(JSON.Error) -> JSON {
        do throws(EncodingError) {
            return try JSON(encoding: copy output)
        } catch {
            guard case .invalidValue(_, let context) = error else { throw .unknown }
            let failure = JSON.Error.typeMismatch(expected: "a value that JSON can hold", got: context.reason)
            throw .at(JSON.Path(context.codingPath), position: nil, failure)
        }
    }
}

extension JSON.Conformance: Swift.Equatable {}
extension JSON.Conformance: Swift.Hashable {}
