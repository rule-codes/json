#if Operation
    public import JSON
    public import Operation

    extension Operation::Operation.Return.Value: JSON.Service.Returning where Output: JSON.Coded {
        @inlinable
        public static func value(of output: Output) throws(JSON.Error) -> JSON? {
            try Output.serialize(output)
        }
    }
#endif
