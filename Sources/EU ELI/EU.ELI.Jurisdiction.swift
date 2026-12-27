import ASCII
public import ISO_3166_1

extension EU.ELI {

    @frozen public enum Jurisdiction: Hashable {

        case country(ISO.`3166`.`1`.Alpha2, code: String)

        case organisation(String)
    }
}

extension EU.ELI.Jurisdiction {

    public init(_ code: some StringProtocol) throws(EU.ELI.Error) {
        let text = String(code)
        guard !text.isEmpty, text.utf8.allSatisfy(ASCII.Classification.isLetter) else {
            throw .invalid(.jurisdiction, text)
        }
        guard text.utf8.count == 2 else {
            self = .organisation(text)
            return
        }
        do throws(ISO.`3166`.`1`.Alpha2.Error) {
            self = .country(try ISO.`3166`.`1`.Alpha2(text), code: text)
        } catch {
            self = .organisation(text)
        }
    }

    public var code: String {
        switch self {
        case .country(_, let code): code
        case .organisation(let code): code
        }
    }
}

extension EU.ELI.Jurisdiction: CustomStringConvertible {

    public var description: String { code }
}
