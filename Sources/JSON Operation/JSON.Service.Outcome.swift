#if Operation
    public import JSON

    extension JSON.Service {
        public enum Outcome<Failure: Swift.Error>: Swift.Sendable {
            case invalid(JSON.Error)
            case failed(Failure)
            case returned(JSON?)
            case unwritable(JSON.Error)
        }
    }

    extension JSON.Service.Outcome: Swift.Equatable where Failure: Swift.Equatable {}
    extension JSON.Service.Outcome: Swift.Hashable where Failure: Swift.Hashable {}
#endif
