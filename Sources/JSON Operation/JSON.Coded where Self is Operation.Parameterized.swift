#if Operation
    public import Coder
    public import JSON
    public import Operation

    extension JSON.Coded where Self: Operation::Operation.Parameterized, Parameters == Void {

        @inlinable
        public static var coder: Map<Void, Self, JSON.Error>.Coder<JSON.Object<>> {
            Map.Coder(
                upstream: JSON.Object(),
                forward: { (_: Void) throws(JSON.Error) in Self(parameters: ()) },
                backward: { (_: borrowing Self) throws(JSON.Error) in () }
            )
        }
    }
#endif
