#if Macros
    public import Coder
    import JSON

    @attached(member, names: named(Coder), named(coder))
    @attached(extension, conformances: JSON.Coded)
    public macro Coded(keys: Coder.Keys = .declared, nulls: Coder.Nulls = .written) =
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
