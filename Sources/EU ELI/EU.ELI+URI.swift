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
            variables[Component.Name.subdivision.variable] = .list(components.subdivisions.map(\.text))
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
        let path = uri.path?.segments ?? []
        var rest = path[...]
        if rest.first?.isEmpty == true { rest = rest.dropFirst() }
        for segment in template.base.path?.segments ?? [] where !segment.isEmpty {
            guard rest.first == segment else {
                throw .base(uri.value)
            }
            rest = rest.dropFirst()
        }
        let fixed = template.segments.count - (template.hasSubdivisions ? 1 : 0)
        guard template.hasSubdivisions ? rest.count >= fixed : rest.count == fixed else {
            throw .segmentCount(rest.count)
        }
        let subdivisionCount = rest.count - fixed
        var values: [Component.Name: String] = [:]
        var subdivisions: [String] = []
        var index = rest.startIndex
        for segment in template.segments {
            switch segment {
            case .literal(let literal):
                guard rest[index] == literal else {
                    throw .literal(expected: literal, found: rest[index])
                }
                index += 1

            case .component(let name):
                values[name] = rest[index]
                index += 1

            case .subdivisions:
                subdivisions = Array(rest[index..<(index + subdivisionCount)])
                index += subdivisionCount
            }
        }
        let components = try Components.parse(values, subdivisions: subdivisions, dates: template.dates)
        try self.init(template: template, components: components)
    }
}

extension EU.ELI.Components {

    internal static func parse(
        _ values: [EU.ELI.Component.Name: String],
        subdivisions: [String],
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
                guard let value = try value(text, .subdivision) else { throw .invalid(.subdivision, text) }
                return value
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
        let yearNumber = try number(year, .year, digits: 4)
        let monthNumber = try month.map { (text: String) throws(EU.ELI.Error) -> Int in try number(text, .month, digits: 2) }
        let dayNumber = try day.map { (text: String) throws(EU.ELI.Error) -> Int in try number(text, .day, digits: 2) }
        do throws(ISO.`8601`.`1`.CalendarDate.Error) {
            return try ISO.`8601`.`1`.CalendarDate.Reduced(year: yearNumber, month: monthNumber, day: dayNumber)
        } catch {
            switch error {
            case .monthOutOfRange(let month): throw .invalid(.month, EU.ELI.digits(month, count: 2))
            case .dayOutOfRange(let day, _, _): throw .invalid(.day, EU.ELI.digits(day, count: 2))
            default: throw .invalid(.year, year)
            }
        }
    }

    private static func number(_ text: String, _ name: EU.ELI.Component.Name, digits: Int) throws(EU.ELI.Error) -> Int {
        guard text.utf8.count == digits, text.utf8.allSatisfy(EU.ELI.isDigit), let value = Int(text) else {
            throw .invalid(name, text)
        }
        return value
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
