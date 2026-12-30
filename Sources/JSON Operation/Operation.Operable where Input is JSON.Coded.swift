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
            let output: Output
            do throws(Failure) {
                output = try await run(owner, input)
            } catch {
                return .failed(error)
            }
            do throws(JSON.Error) {
                return .returned(try Returned.value(of: output))
            } catch {
                return .unwritable(error)
            }
        }
    }
#endif
