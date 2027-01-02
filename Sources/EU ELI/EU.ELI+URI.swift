public import IETF_RFC_3986
import IETF_RFC_6570
import ISO_8601_1

extension EU.ELI {

    public var uri: IETF.RFC.`3986`.URI {
        var variables: [String: IETF.RFC.`6570`.Variable] = [:]
        for name in template.names {
            if let text = components.text(name, dates: template.dates) {
                variables[name.variable] = .string(text)
            }
        }
        if template.hasSubdivisions {
            variables[Component.Name.subdivision.variable] = .list(components.subdivisions.map { $0.text })
        }
        return template.uriTemplate.expand(variables: variables)
    }
}

extension EU.ELI: CustomStringConvertible {

    public var description: String { uri.value }
}

extension EU.ELI {

    public init(_ uri: IETF.RFC.`3986`.URI, template: Template) throws(Error) {
        guard uri.scheme == template.base.scheme, uri.host == template.base.host, uri.port == template.base.port, uri.unheldPort == nil,
            uri.query == nil, uri.fragment == nil
        else {
            throw .base(uri.value)
        }
        let base = template.base.path.segments
        let path = uri.path.segments
        guard path.starts(with: base) else {
            throw .base(uri.value)
        }
        let rest = path.dropFirst(base.count)
        let fixed = template.segments.count - (template.hasSubdivisions ? 1 : 0)
        guard template.hasSubdivisions ? rest.count >= fixed : rest.count == fixed else {
            throw .segmentCount(rest.count)
        }
        let leading = template.segments.prefix { $0 != .subdivisions }
        let trailing = template.segments.dropFirst(leading.count).dropFirst()
        var values: [Component.Name: String] = [:]
        try Self.read(rest, as: leading, into: &values)
        try Self.read(rest.suffix(trailing.count), as: trailing, into: &values)
        let subdivisions = rest.dropFirst(leading.count).dropLast(trailing.count)
        let components = try Components.parse(values, subdivisions: subdivisions, dates: template.dates)
        try self.init(template: template, components: components)
    }

    private static func read(
        _ texts: ArraySlice<String>,
        as segments: ArraySlice<Template.Segment>,
        into values: inout [Component.Name: String]
    ) throws(Error) {
        for (segment, text) in zip(segments, texts) {
            if case .component(let name) = segment {
                values[name] = text
            } else if case .literal(let literal) = segment, literal != text {
                throw .literal(expected: literal, found: text)
            }
        }
    }
}

extension EU.ELI.Components {

    internal static func parse(
        _ values: [EU.ELI.Component.Name: String],
        subdivisions: ArraySlice<String>,
        dates: EU.ELI.Template.Dates
    ) throws(EU.ELI.Error) -> EU.ELI.Components {
        try EU.ELI.Components(
            jurisdiction: try jurisdiction(values[.jurisdiction]),
            agent: try value(values[.agent], .agent),
            subagent: try value(values[.subagent], .subagent),
            date: try date(year: values[.year], month: values[.month], day: values[.day]),
            type: try value(values[.type], .type),
            subtype: try value(values[.subtype], .subtype),
            domain: try value(values[.domain], .domain),
            naturalIdentifier: try value(values[.naturalIdentifier], .naturalIdentifier),
            subdivisions: try subdivisions.map { (text: String) throws(EU.ELI.Error) -> EU.ELI.Component.Value in
                try component(text, .subdivision)
            },
            pointInTime: try date(values[.pointInTime], .pointInTime, dates: dates),
            version: try value(values[.version], .version),
            language: try language(values[.language]),
            format: try value(values[.format], .format),
            publicationDate: try date(values[.publicationDate], .publicationDate, dates: dates),
            sequence: try value(values[.sequence], .sequence)
        )
    }

    private static func value(_ text: String?, _ name: EU.ELI.Component.Name) throws(EU.ELI.Error) -> EU.ELI.Component.Value? {
        guard let text else { return nil }
        return try component(text, name)
    }

    private static func component(_ text: String, _ name: EU.ELI.Component.Name) throws(EU.ELI.Error) -> EU.ELI.Component.Value {
        do throws(EU.ELI.Component.Value.Error) {
            return try EU.ELI.Component.Value(text)
        } catch {
            throw .invalid(name, text)
        }
    }

    private static func jurisdiction(_ text: String?) throws(EU.ELI.Error) -> EU.ELI.Jurisdiction? {
        guard let text else { return nil }
        return try EU.ELI.Jurisdiction(text)
    }

    private static func date(year: String?, month: String?, day: String?) throws(EU.ELI.Error) -> ISO.`8601`.`1`.CalendarDate.Reduced? {
        guard let year else { return nil }
        let yearDate = try reduced(year, to: .year, .year, year)
        guard let month else { return yearDate }
        let monthDate = try reduced("\(year)-\(month)", to: .month, .month, month)
        guard let day else { return monthDate }
        return try reduced("\(year)-\(month)-\(day)", to: .day, .day, day)
    }

    private static func reduced(
        _ text: String,
        to precision: ISO.`8601`.`1`.CalendarDate.Reduced.Precision,
        _ name: EU.ELI.Component.Name,
        _ written: String
    ) throws(EU.ELI.Error) -> ISO.`8601`.`1`.CalendarDate.Reduced {
        guard let date = ISO.`8601`.`1`.CalendarDate.Reduced(extended: text), date.precision == precision else {
            throw .invalid(name, written)
        }
        return date
    }

    private static func date(
        _ text: String?,
        _ name: EU.ELI.Component.Name,
        dates: EU.ELI.Template.Dates
    ) throws(EU.ELI.Error) -> ISO.`8601`.`1`.CalendarDate? {
        guard let text else { return nil }
        let date =
            switch dates {
            case .basic: ISO.`8601`.`1`.CalendarDate(basic: text)
            case .extended: ISO.`8601`.`1`.CalendarDate(extended: text)
            }
        guard let date else {
            throw .invalid(name, text)
        }
        return date
    }

    private static func language(_ text: String?) throws(EU.ELI.Error) -> EU.ELI.Language? {
        guard let text else { return nil }
        return try EU.ELI.Language(text)
    }
}
