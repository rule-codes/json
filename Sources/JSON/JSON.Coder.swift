public import Coder
public import Either
public import RFC_8259

extension JSON {

    public struct Coder: Sendable {

        public let maxDepth: Cardinal

        public let encodeOptions: IETF.RFC.`8259`.Encode.Options

        @inlinable
        public init(
            maxDepth: Cardinal = 512,
            encodeOptions: IETF.RFC.`8259`.Encode.Options = IETF.RFC.`8259`.Encode.Options()
        ) {
            self.maxDepth = maxDepth
            self.encodeOptions = encodeOptions
        }
    }
}

extension JSON.Coder {

    @available(*, deprecated, message: "rewrite: .init(maxDepth: Cardinal(UInt(clamping: $0)))")
    @_disfavoredOverload
    @inlinable
    public init(maxDepth: some BinaryInteger) {
        self.init(maxDepth: Cardinal(UInt(clamping: maxDepth)))
    }

    @available(*, deprecated, message: "rewrite: .init(maxDepth: Cardinal(UInt(clamping: $0)), encodeOptions: $1)")
    @_disfavoredOverload
    @inlinable
    public init(maxDepth: some BinaryInteger, encodeOptions: IETF.RFC.`8259`.Encode.Options) {
        self.init(maxDepth: Cardinal(UInt(clamping: maxDepth)), encodeOptions: encodeOptions)
    }
}

extension JSON.Coder: Coder::Coding {

    public typealias Input = Swift.Span<Byte>
    public typealias Buffer = [UInt8]
    public typealias Output = IETF.RFC.`8259`.Value
    public typealias Failure = Either<IETF.RFC.`8259`.Error, IETF.RFC.`8259`.Encode.Error>

    @inlinable
    public func parse(
        _ input: inout Swift.Span<Byte>
    ) throws(Failure) -> IETF.RFC.`8259`.Value {
        let value: IETF.RFC.`8259`.Value
        do throws(IETF.RFC.`8259`.Error) {
            value = try JSON.Decode.Implementation.parse(input, maxDepth: Int(clamping: maxDepth))
        } catch {
            throw .left(error)
        }

        input = input.extracting(input.count..<input.count)
        return value
    }

    @inlinable
    public func serialize(
        _ output: IETF.RFC.`8259`.Value,
        into buffer: inout [UInt8]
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
