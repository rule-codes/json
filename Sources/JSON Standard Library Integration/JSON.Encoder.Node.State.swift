import IETF_RFC_8259
import JSON

extension JSON.Encoder.Node {
    internal enum State {
        case empty
        case value(IETF.RFC.`8259`.Value)
        case array(Elements)
        case object(Members)
    }
}
