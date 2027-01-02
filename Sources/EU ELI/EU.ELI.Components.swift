import ASCII
public import ISO_8601_1

extension EU.ELI {

    @frozen public struct Components: Hashable {

        public let jurisdiction: Jurisdiction?

        public let agent: Component.Value?

        public let subagent: Component.Value?

        public let date: ISO.`8601`.`1`.CalendarDate.Reduced?

        public let type: Component.Value?

        public let subtype: Component.Value?

        public let domain: Component.Value?

        public let naturalIdentifier: Component.Value?

        public let subdivisions: [Component.Value]

        public let pointInTime: ISO.`8601`.`1`.CalendarDate?

        public let version: Component.Value?

        public let language: Language?

        public let format: Component.Value?

        public let publicationDate: ISO.`8601`.`1`.CalendarDate?

        public let sequence: Component.Value?

        public init(
            jurisdiction: Jurisdiction? = nil,
            agent: Component.Value? = nil,
            subagent: Component.Value? = nil,
            date: ISO.`8601`.`1`.CalendarDate.Reduced? = nil,
            type: Component.Value? = nil,
            subtype: Component.Value? = nil,
            domain: Component.Value? = nil,
            naturalIdentifier: Component.Value? = nil,
            subdivisions: [Component.Value] = [],
            pointInTime: ISO.`8601`.`1`.CalendarDate? = nil,
            version: Component.Value? = nil,
            language: Language? = nil,
            format: Component.Value? = nil,
            publicationDate: ISO.`8601`.`1`.CalendarDate? = nil,
            sequence: Component.Value? = nil
        ) throws(Error) {
            let values: [(Component.Name, Component.Value?)] = [
                (.agent, agent), (.subagent, subagent), (.type, type), (.subtype, subtype), (.domain, domain),
                (.version, version), (.format, format),
            ]
            for case (let name, let value?) in values where value.hasParentheses {
                throw .invalid(name, value.text)
            }
            for subdivision in subdivisions where subdivision.hasParentheses {
                throw .invalid(.subdivision, subdivision.text)
            }
            if let sequence, !sequence.text.utf8.allSatisfy(ASCII.Classification.isDigit) || sequence.text.utf8.allSatisfy({ $0 == UInt8(ascii: "0") }) {
                throw .invalid(.sequence, sequence.text)
            }
            self.jurisdiction = jurisdiction
            self.agent = agent
            self.subagent = subagent
            self.date = date
            self.type = type
            self.subtype = subtype
            self.domain = domain
            self.naturalIdentifier = naturalIdentifier
            self.subdivisions = subdivisions
            self.pointInTime = pointInTime
            self.version = version
            self.language = language
            self.format = format
            self.publicationDate = publicationDate
            self.sequence = sequence
        }
    }
}

extension EU.ELI.Components {

    public var year: Int? { date?.year }

    public var month: Int? { date?.month }

    public var day: Int? { date?.day }
}

extension EU.ELI.Components {

    internal func has(_ name: EU.ELI.Component.Name) -> Bool {
        text(name, dates: .basic) != nil
    }

    internal func text(_ name: EU.ELI.Component.Name, dates: EU.ELI.Template.Dates) -> String? {
        switch name {
        case .jurisdiction: jurisdiction?.code
        case .agent: agent?.text
        case .subagent: subagent?.text
        case .year: date.map { EU.ELI.digits($0.year, count: 4) }
        case .month: date?.month.map { EU.ELI.digits($0, count: 2) }
        case .day: date?.day.map { EU.ELI.digits($0, count: 2) }
        case .type: type?.text
        case .subtype: subtype?.text
        case .domain: domain?.text
        case .naturalIdentifier: naturalIdentifier?.text
        case .subdivision: subdivisions.isEmpty ? nil : subdivisions.map { $0.text }.joined(separator: "/")
        case .pointInTime: pointInTime.map { dates == .extended ? $0.extended : $0.basic }
        case .version: version?.text
        case .language: language?.code
        case .format: format?.text
        case .publicationDate: publicationDate.map { dates == .extended ? $0.extended : $0.basic }
        case .sequence: sequence?.text
        }
    }
}
