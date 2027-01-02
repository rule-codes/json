#if Operation
    public import JSON
    public import JSON_Operation

    extension JSON.Service {
        public enum Laws {}
    }

    extension JSON.Service.Laws {

        public static func answers<Returned: JSON.Service.Returning>(
            _: Returned.Type,
            to first: Returned.Output,
            asTo second: Returned.Output
        ) throws(JSON.Error) -> Bool {
            let one = try Returned.value(of: first)
            let other = try Returned.value(of: second)
            return (one == nil) == (other == nil)
        }
    }
#endif
