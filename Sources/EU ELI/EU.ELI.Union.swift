public import IETF_RFC_3986

extension EU.ELI {

    @frozen public enum Union {}
}

extension EU.ELI.Union {

    public static let base = IETF.RFC.`3986`.URI(unchecked: "http://data.europa.eu/eli")
}

extension EU.ELI.Union.Work {

    internal var segments: [EU.ELI.Template.Segment] {
        switch self {
        case .act:
            [.component(.type), .component(.year), .component(.naturalIdentifier), .subdivisions]

        case .treaty:
            [.literal("treaty"), .component(.naturalIdentifier), .subdivisions]
        }
    }

    internal var versions: [EU.ELI.Union.Version] {
        switch self {
        case .act: EU.ELI.Union.Version.allCases.filter { $0 != .signature }
        case .treaty: EU.ELI.Union.Version.allCases
        }
    }
}

extension EU.ELI.Union.Version {

    internal var segments: [EU.ELI.Template.Segment] {
        switch self {
        case .corrigendumSequence:
            [.literal("corrigendum"), .component(.publicationDate), .component(.sequence), .literal("oj")]

        case .corrigendum:
            [.literal("corrigendum"), .component(.publicationDate), .literal("oj")]

        case .officialJournal:
            [.literal("oj")]

        case .signature:
            [.literal("sign")]

        case .consolidated:
            [.component(.pointInTime)]

        case .abstract:
            []
        }
    }
}

extension EU.ELI.Union.Expression {

    internal var segments: [EU.ELI.Template.Segment] {
        switch self {
        case .work: []
        case .language: [.component(.language)]
        case .languageAndFormat: [.component(.language), .component(.format)]
        }
    }
}

extension EU.ELI.Template {

    public static func eu(
        _ version: EU.ELI.Union.Version,
        _ expression: EU.ELI.Union.Expression = .work,
        of work: EU.ELI.Union.Work = .act
    ) -> EU.ELI.Template {
        EU.ELI.Union.table[(work.ordinal * 6 + version.ordinal) * 3 + expression.ordinal]
    }
}

extension EU.ELI.Union {

    internal static let table: [EU.ELI.Template] = Work.allCases.flatMap { work in
        Version.allCases.flatMap { version in
            Expression.allCases.map { expression in
                EU.ELI.Template(
                    unchecked: base,
                    segments: work.segments + version.segments + expression.segments,
                    dates: .extended
                )
            }
        }
    }
}

extension EU.ELI.Union.Work {

    internal var ordinal: Int {
        switch self {
        case .act: 0
        case .treaty: 1
        }
    }
}

extension EU.ELI.Union.Version {

    internal var ordinal: Int {
        switch self {
        case .corrigendumSequence: 0
        case .corrigendum: 1
        case .officialJournal: 2
        case .signature: 3
        case .consolidated: 4
        case .abstract: 5
        }
    }
}

extension EU.ELI.Union.Expression {

    internal var ordinal: Int {
        switch self {
        case .work: 0
        case .language: 1
        case .languageAndFormat: 2
        }
    }
}

extension EU.ELI.Union {

    public static let templates: [EU.ELI.Template] = Work.allCases.flatMap { work in
        work.versions.flatMap { version in
            Expression.allCases.reversed().map { expression in EU.ELI.Template.eu(version, expression, of: work) }
        }
    }
}

extension EU.ELI {

    public init(eu uri: IETF.RFC.`3986`.URI) throws(Error) {
        guard let eli = Union.match(uri) else {
            throw .notEU(uri.value)
        }
        self = eli
    }

    public init(eu text: some StringProtocol) throws(Error) {
        let uri: IETF.RFC.`3986`.URI
        do throws(IETF.RFC.`3986`.Error) {
            uri = try IETF.RFC.`3986`.URI(text)
        } catch {
            throw .notEU(String(text))
        }
        try self.init(eu: uri)
    }
}

extension EU.ELI.Union {

    internal static func match(_ uri: IETF.RFC.`3986`.URI) -> EU.ELI? {
        for template in templates {
            do throws(EU.ELI.Error) {
                let eli = try EU.ELI(uri, template: template)
                if eli.components.type.map(isType) ?? true, eli.components.subdivisions.allSatisfy(isSubdivision) {
                    return eli
                }
            } catch {
                continue
            }
        }
        return nil
    }

    internal static func isSubdivision(_ value: EU.ELI.Component.Value) -> Bool {
        let parts = value.text.split(separator: "_", maxSplits: 1, omittingEmptySubsequences: false)
        return parts.count == 2 && !parts[0].isEmpty && !parts[1].isEmpty
            && parts[0].utf8.allSatisfy { (UInt8(ascii: "a")...UInt8(ascii: "z")).contains($0) }
    }

    internal static func isType(_ value: EU.ELI.Component.Value) -> Bool {
        value.text == "C"
            || value.text.utf8.allSatisfy { (UInt8(ascii: "a")...UInt8(ascii: "z")).contains($0) || $0 == UInt8(ascii: "_") }
    }
}
