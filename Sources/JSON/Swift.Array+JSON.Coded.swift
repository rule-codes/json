extension Swift.Array: JSON.Coded where Element: JSON.Coded {

    @inlinable
    public static var coder: JSON.Array<Element.Codec> { JSON.Array(Element.coder) }
}
