extension Optional: JSON.Coded where Wrapped: JSON.Coded {

    @inlinable
    public static var coder: JSON.Optional<Wrapped.Codec> { JSON.Optional(Wrapped.coder) }
}
