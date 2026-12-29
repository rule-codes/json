extension Swift.Range: JSON.Coded where Bound: JSON.Coded {

    @inlinable
    public static var coder: JSON.Range<Bound.Codec> { JSON.Range(Bound.coder) }
}
