#if Decimal
    public import Decimal
    import IETF_RFC_8259
    public import JSON

    extension JSON {

        @frozen public struct Decimal: Hashable, Sendable {

            public let text: Swift::String

            @usableFromInline
            internal init(unchecked text: Swift::String) {
                self.text = text
            }
        }
    }

    extension JSON.Decimal {

        public init(text: Swift::String) throws(JSON.Error) {
            guard IETF.RFC.`8259`.Number.Original(utf8: text) != nil else {
                throw .typeMismatch(expected: "decimal number", got: "\"\(text)\"")
            }
            self.init(unchecked: text)
        }

        public init(_ value: Decimal::Decimal.Format128) throws(JSON.Error) {
            var bytes: [UInt8] = []
            value.text.render(appending: &bytes)
            let text = Swift::String(decoding: bytes, as: UTF8.self)
            guard value.isFinite else { throw .typeMismatch(expected: "a finite number", got: text) }
            self.init(unchecked: text)
        }

        public var value: Decimal::Decimal.Format128? {
            do throws(Decimal::Decimal.Error) {
                let value = try Decimal::Decimal.Format128.text(text.utf8Span.span)
                return value.isFinite ? value : nil
            } catch {
                return nil
            }
        }
    }

    extension JSON.Decimal: ExpressibleByIntegerLiteral {

        public init(integerLiteral value: Int64) {
            self.init(unchecked: Swift::String(value))
        }
    }

    extension JSON.Decimal: CustomStringConvertible {

        public var description: Swift::String { text }
    }
#endif
