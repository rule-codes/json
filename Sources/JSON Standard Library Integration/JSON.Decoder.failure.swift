import IETF_RFC_8259
import JSON

extension JSON.Decoder {

    internal func failure<Value>(_ error: DecodingError, decoding type: Value.Type) -> (place: UInt64, failure: JSON.Error) {
        func expected(_ type: Any.Type) -> Swift::String {
            if type == (any UnkeyedDecodingContainer).self { return "array" }
            let name = "\(type)"
            return name.hasPrefix("KeyedDecodingContainer<") ? "object" : name
        }
        let (found, isWhole) = reached(error.codingPath)
        let place = if case .text(let document) = found.source { document.start } else { UInt64.zero }
        let failure: JSON.Error =
            switch error {
            case .typeMismatch(let type, _), .valueNotFound(let type, _):
                .typeMismatch(expected: expected(type), got: isWhole ? found.kind : "nothing")

            case .keyNotFound(let key, _): .missingKey(key.stringValue)
            case .dataCorrupted(let context): .typeMismatch(expected: "\(type)", got: context.reason)
            @unknown default: .unknown
            }
        return (place, failure)
    }

    private func reached(_ path: [any CodingKey]) -> (decoder: JSON.Decoder, isWhole: Swift::Bool) {
        var found = self
        for key in path {
            guard let next = found.source(under: key) else { return (found, false) }
            found = JSON.Decoder(source: next, codingPath: codingPath, form: form, level: level)
        }
        return (found, true)
    }

    private func source(under key: any CodingKey) -> Source? {
        do throws(DecodingError) {
            guard let index = (key as? JSON.Decoder.Key)?.intValue else {
                let name = IETF.RFC.`8259`.Object.Name(key.stringValue)
                return try members()?.last { IETF.RFC.`8259`.Object.Name($0.key) == name }?.source
            }
            guard let elements = try elements(), elements.indices.contains(index) else { return nil }
            return elements[index]
        } catch {
            return nil
        }
    }
}
