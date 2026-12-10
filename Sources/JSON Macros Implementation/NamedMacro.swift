import SwiftSyntax
import SwiftSyntaxMacros

public enum NamedMacro: PeerMacro {
}

extension NamedMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) -> [DeclSyntax] {
        []
    }
}
