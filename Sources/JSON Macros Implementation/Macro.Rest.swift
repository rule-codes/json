#if Macros
    import SwiftSyntax
    import SwiftSyntaxMacros

    extension Macro {
        public enum Rest {}
    }

    extension Macro.Rest: PeerMacro {
        public static func expansion(
            of node: AttributeSyntax,
            providingPeersOf declaration: some DeclSyntaxProtocol,
            in context: some MacroExpansionContext
        ) -> [DeclSyntax] {
            []
        }
    }
#endif
