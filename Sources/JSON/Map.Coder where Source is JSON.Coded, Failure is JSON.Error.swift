public import Coder

extension Map.Coder where Source: JSON.Coded, Target: Copyable & Escapable, Upstream == Source.Codec, Failure == JSON.Error {

    @inlinable
    public init<Conversion: Coder::Coder.Conversion>(_ conversion: Conversion.Type)
    where Conversion.Coded == Source, Conversion.Value == Target {
        self.init(
            upstream: Source.coder,
            forward: { (coded: consuming Source) throws(JSON.Error) in
                do throws(Coder::Coder.Refusal) {
                    return try Conversion.value(coded)
                } catch {
                    throw JSON.Error(error)
                }
            },
            backward: { (value: borrowing Target) throws(JSON.Error) in Conversion.coded(copy value) }
        )
    }
}
