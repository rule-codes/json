#if ISO_3166
    public import Coder
    public import ISO_3166_2
    public import JSON

    extension ISO.`3166`.`2`.Territory: JSON.Coded {

        @usableFromInline
        internal static func validated(_ text: consuming String) throws(JSON.Error) -> ISO.`3166`.`2`.Territory {
            do throws(ISO.`3166`.`2`.Territory.Error) {
                return try ISO.`3166`.`2`.Territory(copy text)
            } catch {
                throw .typeMismatch(expected: "ISO 3166 territory", got: "\"\(text)\" (\(error))")
            }
        }

        @usableFromInline
        internal static func text(_ territory: borrowing ISO.`3166`.`2`.Territory) throws(JSON.Error) -> String {
            territory.value
        }

        @inlinable
        public static var coder: Map<String, ISO.`3166`.`2`.Territory, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: validated, backward: text)
        }
    }
#endif
