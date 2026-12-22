public import Coder

extension Map.Coder: JSON.Coding
where
    Upstream: JSON.Coding,
    Target: Copyable & Escapable,
    Failure == JSON.Error
{
    @inlinable
    public var shape: JSON.Shape { upstream.shape }

    @inlinable
    public func json(_ output: borrowing Target) throws(JSON.Error) -> JSON {
        try upstream.json(backward(output))
    }

    @inlinable
    public func parse(json: JSON) throws(JSON.Error) -> Target {
        try forward(upstream.parse(json: json))
    }
}
