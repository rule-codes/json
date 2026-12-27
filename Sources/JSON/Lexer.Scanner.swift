public import IETF_RFC_8259
public import Lexer

extension Lexer::Lexer.Scanner {

    @inlinable
    package func place(at cursor: Text.Position) -> IETF.RFC.`8259`.Position {
        guard let location = location(at: cursor) else {
            preconditionFailure()
        }
        return IETF.RFC.`8259`.Position(offset: cursor, location: location)
    }
}
