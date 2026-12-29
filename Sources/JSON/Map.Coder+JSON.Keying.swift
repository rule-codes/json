public import Coder

extension Map.Coder: JSON.Keying
where
    Upstream: JSON.Keying,
    Target: Copyable & Escapable,
    Failure == JSON.Error
{
    @inlinable
    public func name(_ output: borrowing Target) throws(JSON.Error) -> Swift::String {
        try upstream.name(backward(output))
    }

    @inlinable
    public func parse(name: Swift::String) throws(JSON.Error) -> Target {
        try forward(upstream.parse(name: name))
    }
}
