#if Decimal
    public import Coder
    public import Decimal
    public import JSON

    extension Decimal::Decimal.Format128 {

        @usableFromInline
        internal static func jsonValue(_ text: consuming Swift::String) throws(JSON.Error) -> Decimal::Decimal.Format128 {
            let text = copy text
            do throws(Decimal::Decimal.Error) {
                let value = try Decimal::Decimal.Format128.text(text.utf8Span.span)
                guard value.isFinite else { throw .syntax(offset: 0) }
                return value
            } catch {
                throw .typeMismatch(expected: "decimal number", got: "\"\(text)\"")
            }
        }

        @usableFromInline
        internal static func jsonText(_ value: borrowing Decimal::Decimal.Format128) throws(JSON.Error) -> Swift::String {
            var bytes: [UInt8] = []
            value.text.render(appending: &bytes)
            return Swift::String(decoding: bytes, as: UTF8.self)
        }
    }

    extension Decimal::Decimal.Format128: JSON.Coded {

        @inlinable
        public static var coder: Map<Swift::String, Decimal::Decimal.Format128, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: jsonValue, backward: jsonText)
        }
    }
#endif
