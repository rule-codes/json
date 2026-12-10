import IETF_RFC_8259

extension JSON.Decoder {

    internal indirect enum Source {
        case value(IETF.RFC.`8259`.Value)
        case text(JSON.Decoder.Document, Range<Int>)
    }
}
