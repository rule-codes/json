import SwiftSyntax
import SwiftSyntaxMacros

public enum AbsentMacro: PeerMacro {
}

extension AbsentMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) -> [DeclSyntax] {
        []
    }
}
