import SwiftDiagnostics

extension CodedMacro {
    struct Message {
        let text: String
    }
}

extension CodedMacro.Message: DiagnosticMessage {
    var message: String { text }
    var diagnosticID: MessageID { MessageID(domain: "JSON", id: "Coded") }
    var severity: DiagnosticSeverity { .error }
}
