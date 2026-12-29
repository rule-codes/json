extension Swift.InlineArray: JSON.Coded where Element: JSON.Coded {

    @inlinable
    public static var coder: JSON.Inline<count, Element.Codec> { JSON.Inline(Element.coder) }
}
