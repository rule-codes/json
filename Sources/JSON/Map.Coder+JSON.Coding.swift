public import Coder

extension Map.Coder: JSON.Coding
where
    Upstream: JSON.Coding,
    Target: Copyable & Escapable,
    Failure == JSON.Error
{
    @inlinable
    public var shape: JSON.Shape { upstream.shape }
}
