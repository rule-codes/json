#if Operation
    public import JSON
    public import Operation

    extension Operation::Operation.Return.Nothing: JSON.Service.Returning {
        @inlinable
        public static func value(of output: Void) -> JSON? {
            nil
        }
    }
#endif
