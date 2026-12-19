#if Domain
    public import Domain
    public import Coder
    public import JSON

    extension Domain: JSON.Coded {

        @usableFromInline
        internal static func validated(_ text: String) throws(JSON.Error) -> Domain {
            do throws(Domain.Error) {
                return try Domain(text)
            } catch {
                throw .typeMismatch(expected: "domain name", got: "\"\(text)\"")
            }
        }

        @usableFromInline
        internal static func text(_ value: borrowing Domain) throws(JSON.Error) -> String {
            value.name
        }

        @inlinable
        public static var coder: Map<String, Domain, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: validated, backward: text)
        }
    }

#endif
