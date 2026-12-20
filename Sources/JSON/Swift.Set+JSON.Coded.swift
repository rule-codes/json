extension Swift.Set: JSON.Coded where Element: JSON.Coded {

    @inlinable
    public static var coder: JSON.Set<Element.Codec> { JSON.Set(Element.coder) }
}
