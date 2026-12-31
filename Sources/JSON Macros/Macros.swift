#if Macros
    public import Coder
    import JSON

    @attached(member, names: named(Coder), named(coder), named(parse), named(serialize))
    @attached(extension, conformances: JSON.Coded)
    public macro Coded(_ formats: any Coder.Format.Type..., keys: Coder.Keys = .declared, nulls: Coder.Nulls = .written) =
        #externalMacro(
            module: "JSON_Macros_Implementation",
            type: "Macro"
        )

    @attached(peer)
    public macro Rest() =
        #externalMacro(
            module: "JSON_Macros_Implementation",
            type: "Macro.Rest"
        )
#endif
