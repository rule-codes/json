public import Coder

extension JSON {

    public typealias Converted<Conversion: Coder::Coder.Conversion> = Map<Conversion.Coded, Conversion.Value, JSON.Error>.Coder<Conversion.Coded.Codec>
    where Conversion.Coded: JSON.Coded
}
