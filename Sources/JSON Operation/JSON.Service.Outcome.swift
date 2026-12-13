#if Operation
    public import JSON

    extension JSON.Service {
        public enum Outcome<Failure: Swift.Error> {
            case invalid(JSON.Error)
            case failed(Failure)
            case returned(JSON?)
        }
    }
#endif
