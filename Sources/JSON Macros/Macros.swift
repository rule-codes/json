import JSON

@attached(member, names: named(Coder), named(coder))
@attached(extension, conformances: JSON.Coded)
public macro Coded() =
    #externalMacro(
        module: "JSON_Macros_Implementation",
        type: "CodedMacro"
    )

@attached(peer)
public macro Absent<Value>(_ value: Value) =
    #externalMacro(
        module: "JSON_Macros_Implementation",
        type: "AbsentMacro"
    )
