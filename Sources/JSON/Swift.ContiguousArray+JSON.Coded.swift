extension Swift.ContiguousArray: JSON.Coded where Element: JSON.Coded {

    @inlinable
    public static var coder: JSON.Contiguous<Element.Codec> { JSON.Contiguous(Element.coder) }
}
