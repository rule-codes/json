public import Coder

extension Coder::Coder.Member where Format == JSON.Format, Value: JSON.Coding {

    @inlinable
    public func shape(in trail: inout JSON.Shape.Trail, presence: JSON.Shape.Member.Presence, description: Swift::String? = nil) -> JSON.Shape.Member {
        JSON.Shape.Member(key: name.text, shape: value.shape(in: &trail), isRequired: presence == .required, description: description)
    }

    @inlinable
    public func write(_ output: borrowing Value.Output, into members: inout [(Swift::String, JSON)]) throws(JSON.Error) {
        guard !value.omits(output) else { return }
        do throws(JSON.Error) {
            members.append((name.text, try value.json(output)))
        } catch {
            throw JSON.Error(error, under: .member(name.text))
        }
    }
}
