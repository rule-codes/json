public import Byte
public import Coder
public import Either
public import IETF_RFC_8259

extension JSON {

    // UNFROZEN: coder options; more encode and decode options will join them
    public struct Coder: Sendable {

        public let depth: Cardinal

        public let encodeOptions: IETF.RFC.`8259`.Encode.Options

        @inlinable
        public init(
            depth: Cardinal = 512,
            encodeOptions: IETF.RFC.`8259`.Encode.Options = IETF.RFC.`8259`.Encode.Options()
        ) {
            self.depth = depth
            self.encodeOptions = encodeOptions
        }
    }
}

extension JSON.Coder: Coder::Coding {

    public typealias Input = Swift.Span<Byte>
    public typealias Buffer = [Byte]
    public typealias Output = IETF.RFC.`8259`.Value
    public typealias Failure = Either<IETF.RFC.`8259`.Error, IETF.RFC.`8259`.Encode.Error>

    @inlinable
    public func parse(
        _ input: inout Swift.Span<Byte>
    ) throws(Failure) -> IETF.RFC.`8259`.Value {
        let value: IETF.RFC.`8259`.Value
        do throws(IETF.RFC.`8259`.Error) {
            value = try JSON.Decode.Implementation.parse(input, depth: Int(clamping: depth))
        } catch {
            throw .left(error)
        }

        input = input.extracting(input.count..<input.count)
        return value
    }

    @inlinable
    public func serialize(
        _ output: IETF.RFC.`8259`.Value,
        into buffer: inout [Byte]
    ) throws(Failure) {
        var encoder = IETF.RFC.`8259`.Encode.Encoder(options: encodeOptions)
        do throws(IETF.RFC.`8259`.Encode.Error) {
            try encoder.encode(output, into: &buffer)
        } catch {
            throw .right(error)
        }
    }
}

extension IETF.RFC.`8259`.Value {

    @inlinable
    public static var coder: JSON.Coder { JSON.Coder() }
}

extension JSON.Coder: Swift.Equatable {}
extension JSON.Coder: Swift.Hashable {}
