#if Operation
    public import JSON

    extension JSON.Service {
        public protocol Returning {
            associatedtype Output

            static func value(of output: Output) throws(JSON.Error) -> JSON?
        }
    }
#endif
