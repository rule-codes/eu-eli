public import IETF_RFC_3986
public import IETF_RFC_6570

extension EU.ELI {

    @frozen public struct Template: Hashable {

        public let base: IETF.RFC.`3986`.URI

        public let segments: [Template.Segment]

        public let dates: Template.Dates

        public let uriTemplate: IETF.RFC.`6570`.Template

        public init(
            base: IETF.RFC.`3986`.URI,
            segments: [Template.Segment],
            dates: Template.Dates = .basic
        ) throws(Error) {
            guard base.scheme != nil, let host = base.host, host != .registeredName(""), base.unheldPort == nil,
                base.query == nil, base.fragment == nil,
                !base.value.hasSuffix("/")
            else {
                throw .base(base.value)
            }
            var names: Set<Component.Name> = []
            for segment in segments {
                switch segment {
                case .literal(let literal):
                    guard isToken(literal, parentheses: false) else {
                        throw .template(literal)
                    }

                case .component(let name):
                    guard name != .subdivision, names.insert(name).inserted else {
                        throw .template(name.variable)
                    }

                case .subdivisions:
                    guard names.insert(.subdivision).inserted else {
                        throw .template(Component.Name.subdivision.variable)
                    }
                }
            }
            for (name, requirement) in [(Component.Name.month, Component.Name.year), (.day, .month)]
            where names.contains(name) && !names.contains(requirement) {
                throw .missing(requirement)
            }
            var text = base.value
            for segment in segments {
                switch segment {
                case .literal(let literal):
                    text += "/" + literal

                case .component(let name):
                    text += "/{+" + name.variable + "}"

                case .subdivisions:
                    text += "{/" + Component.Name.subdivision.variable + "*}"
                }
            }
            do throws(IETF.RFC.`6570`.Error) {
                self.uriTemplate = try IETF.RFC.`6570`.Template(text)
            } catch {
                throw .template(text)
            }
            self.base = base
            self.segments = segments
            self.dates = dates
        }
    }
}

extension EU.ELI.Template {

    internal init(_ work: EU.ELI.Union.Work, _ version: EU.ELI.Union.Version, _ expression: EU.ELI.Union.Expression) {
        do throws(EU.ELI.Error) {
            self = try EU.ELI.Template(
                base: EU.ELI.Union.base,
                segments: work.segments + version.segments + expression.segments,
                dates: .extended
            )
        } catch {
            preconditionFailure()
        }
    }
}

extension EU.ELI.Template {

    internal var names: [EU.ELI.Component.Name] {
        segments.compactMap {
            if case .component(let name) = $0 { name } else { nil }
        }
    }

    internal var hasSubdivisions: Bool {
        segments.contains(.subdivisions)
    }
}

extension EU.ELI.Template: CustomStringConvertible {

    public var description: String { uriTemplate.value }
}
