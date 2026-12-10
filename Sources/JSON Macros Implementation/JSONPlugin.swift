import SwiftCompilerPlugin
import SwiftSyntaxMacros

@main
struct JSONPlugin: CompilerPlugin {
    let providingMacros: [any Macro.Type] = [
        CodedMacro.self,
        AbsentMacro.self,
        NamedMacro.self,
    ]
}
