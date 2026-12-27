import IETF_RFC_3986

extension EU.ELI {

    internal static func isToken(_ text: some StringProtocol, parentheses: Bool) -> Bool {
        !text.isEmpty
            && text.utf8.allSatisfy {
                IETF.RFC.`3986`.Grammar.isUnreserved($0)
                    || (parentheses && ($0 == UInt8(ascii: "(") || $0 == UInt8(ascii: ")")))
            }
    }

    internal static func digits(_ value: Int, count: Int) -> String {
        let text = String(value)
        return String(repeating: "0", count: max(0, count - text.count)) + text
    }
}
