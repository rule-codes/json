public import IETF_RFC_8259

extension IETF.RFC.`8259`.Value {

    @inlinable
    public init(_ json: JSON) {
        self = json.raw
    }
}
