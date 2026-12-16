#if Operation
    public import JSON
    public import Operation

    extension Operation::Operation.Return.Value: JSON.Service.Returning where Output: JSON.Coded {
        @inlinable
        public static func value(of output: Output) -> JSON? {
            Output.serialize(output)
        }
    }
#endif
