#if Foundation
    import Foundation
    import JSON
    import JSON_Foundation_Integration
    import Testing

    enum Oracle {

        static func agree<Value: Codable, Seen: Equatable>(_ values: [Value], _ seen: ([Value]) -> Seen) throws {
            let ours = try JSON.Foundation.encode(values)
            let theirs = try JSONEncoder().encode(values)
            #expect(String(decoding: ours, as: UTF8.self) == String(decoding: theirs, as: UTF8.self))
            let reference = seen(try JSONDecoder().decode([Value].self, from: theirs))
            #expect(seen(try JSON.Foundation.decode([Value].self, from: theirs)) == reference)
            #expect(seen(try JSONDecoder().decode([Value].self, from: ours)) == reference)
        }

        static func same<Value: Decodable & Equatable>(_ type: Value.Type, _ texts: [String]) {
            for text in texts {
                let data = Data(text.utf8)
                let ours = Result { try JSON.Foundation.decode(Value.self, from: data) }
                let theirs = Result { try JSONDecoder().decode(Value.self, from: data) }
                switch (ours, theirs) {
                case (.success(let ours), .success(let theirs)): #expect(ours == theirs, "\(text)")
                case (.failure(let ours), .failure(let theirs)): #expect(shape(ours) == shape(theirs), "\(text)")
                default: Issue.record("\(text): \(ours) is not \(theirs)")
                }
            }
        }

        static func refuse<Value: Decodable & Equatable>(_ type: Value.Type, _ texts: [String]) {
            same(type, texts)
            for text in texts {
                #expect(throws: DecodingError.self) { try JSON.Foundation.decode(Value.self, from: Data(text.utf8)) }
            }
        }

        static func refuseToEncode<Value: Encodable>(_ value: Value) {
            #expect(throws: EncodingError.self) { try JSONEncoder().encode(value) }
            do throws(EncodingError) {
                _ = try JSON.Foundation.encode(value)
                Issue.record("Expected \(value) to be refused")
            } catch {
                guard case .invalidValue = error else {
                    Issue.record("Expected an invalid value, got \(error)")
                    return
                }
            }
        }

        static func sorted(_ data: Data) throws -> Data {
            try JSONSerialization.data(withJSONObject: JSONSerialization.jsonObject(with: data), options: [.sortedKeys])
        }

        static func shape(_ error: any Swift.Error) -> String {
            func path(_ context: DecodingError.Context) -> String {
                context.codingPath.map(\.stringValue).joined(separator: ".")
            }
            return switch error as? DecodingError {
            case .typeMismatch(let type, let context): "typeMismatch \(type) \(path(context))"
            case .valueNotFound(let type, let context): "valueNotFound \(type) \(path(context))"
            case .keyNotFound(let key, let context): "keyNotFound \(key.stringValue) \(path(context))"
            case .dataCorrupted(let context): "dataCorrupted \(path(context))"
            default: "\(error)"
            }
        }
    }
#endif
