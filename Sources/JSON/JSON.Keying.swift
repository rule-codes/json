public import Coder

extension JSON {

    public protocol Keying<Output>: JSON.Coding {
        func name(_ output: borrowing Output) throws(JSON.Error) -> Swift::String

        func parse(name: Swift::String) throws(JSON.Error) -> Output
    }
}
