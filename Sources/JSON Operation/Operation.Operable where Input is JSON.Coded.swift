#if Operation
    public import JSON
    public import Operation

    extension Operation::Operation.Operable
    where
        Self: Operation::Operation.Returning,
        Input: JSON.Coded,
        Returned: JSON.Service.Returning,
        Returned.Output == Output
    {
        @inlinable
        public static func serve(_ arguments: JSON, on owner: Owner) async -> JSON.Service.Outcome<Failure> {
            let input: Input
            do throws(JSON.Error) {
                input = try Input.deserialize(arguments)
            } catch {
                return .invalid(error)
            }
            do throws(Failure) {
                return .returned(Returned.value(of: try await run(owner, input)))
            } catch {
                return .failed(error)
            }
        }
    }
#endif
