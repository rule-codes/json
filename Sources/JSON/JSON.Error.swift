public import Coder
public import IETF_RFC_8259

extension JSON {

    // UNFROZEN: a list of failures; new kinds of failure will join it
    public enum Error: Swift.Error, Hashable {

        case typeMismatch(expected: Swift::String, got: Swift::String)

        case missingKey(Swift::String)

        case invalid(reason: Swift::String)

        case invalidSyntax(message: Swift::String, location: Text.Location)

        case emptyInput

        case depthExceeded(limit: Int)

        case unknown

        indirect case at(JSON.Path, position: IETF.RFC.`8259`.Position?, JSON.Error)

        @usableFromInline
        internal init(_ error: IETF.RFC.`8259`.Error) {
            switch error {
            case .unexpectedToken(let pos, _, _):
                self = .invalidSyntax(
                    message: "Unexpected token",
                    location: pos.location
                )

            case .unexpectedEndOfInput(let pos, _):
                self =
                    if pos.offset == .zero {
                        .emptyInput
                    } else {
                        .invalidSyntax(
                            message: "Unexpected end of input",
                            location: pos.location
                        )
                    }

            case .invalidNumber(let pos, let reason):
                self = .invalidSyntax(
                    message: "Invalid number: \(reason)",
                    location: pos.location
                )

            case .invalidString(let pos, let reason):
                self = .invalidSyntax(
                    message: "Invalid string: \(reason)",
                    location: pos.location
                )

            case .invalidUTF8(let pos, _):
                self = .invalidSyntax(
                    message: "Invalid UTF-8 sequence",
                    location: pos.location
                )

            case .depthExceeded(_, let limit):
                self = .depthExceeded(limit: limit)

            case .trailingContent(let pos):
                self = .invalidSyntax(
                    message: "Trailing content after JSON value",
                    location: pos.location
                )
            }
        }
    }
}

extension JSON.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .typeMismatch(let expected, let got):
            return "Type mismatch: expected \(expected), got \(got)"

        case .missingKey(let key):
            return "Missing required key: '\(key)'"

        case .invalid(let reason):
            return "Invalid value: \(reason)"

        case .invalidSyntax(let message, let location):
            return "JSON syntax error at \(location): \(message)"

        case .emptyInput:
            return "Empty input"

        case .depthExceeded(let limit):
            return "Nesting depth exceeded limit of \(limit)"

        case .unknown:
            return "Unknown JSON error"

        case .at(let path, let position, let error):
            let places = (path.steps.isEmpty ? [] : ["\(path)"]) + (position.map { ["byte \($0.offset)"] } ?? [])
            return places.isEmpty ? "\(error)" : "at \(places.joined(separator: ", ")): \(error)"
        }
    }
}

extension JSON.Error {
    public var cause: JSON.Error {
        if case .at(_, _, let error) = self { return error.cause }
        return self
    }

    public init(_ error: JSON.Error, under step: JSON.Path.Step?, at position: @autoclosure () -> IETF.RFC.`8259`.Position? = nil) {
        switch error {
        case .at(var path, let found, let inner):
            if let step { path.steps.insert(step, at: 0) }
            self = .at(path, position: found, inner)

        default:
            self = .at(JSON.Path(step.map { [$0] } ?? []), position: position(), error)
        }
    }

    @usableFromInline
    internal var unplaced: JSON.Error {
        guard case .at(let path, _, let error) = self else { return self }
        return .at(path, position: nil, error)
    }
}

extension JSON.Error {

    @inlinable
    public init(_ refusal: Coder::Coder.Refusal) { self = .typeMismatch(expected: refusal.expected, got: refusal.found) }
}
