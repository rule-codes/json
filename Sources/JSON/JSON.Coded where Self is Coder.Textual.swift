public import Coder

extension JSON.Coded where Self: Coder::Coder.Textual {

    @inlinable
    public static var coder: Map<Swift::String, Self, JSON.Error>.Coder<JSON.String> {
        Map.Coder(
            upstream: JSON.String(),
            forward: { (text: consuming Swift::String) throws(JSON.Error) in
                do throws(Coder::Coder.Refusal) {
                    return try Self(coded: text)
                } catch {
                    throw .typeMismatch(expected: error.expected, got: error.found)
                }
            },
            backward: { (value: borrowing Self) throws(JSON.Error) in value.coded }
        )
    }
}
