extension Swift.PartialRangeUpTo: JSON.Coded where Bound: JSON.Coded {

    @inlinable
    public static var coder: JSON.Range<Bound.Codec>.Upper { JSON.Range.Upper(Bound.coder) }
}
