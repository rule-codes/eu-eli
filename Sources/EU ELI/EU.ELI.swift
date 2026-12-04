public import EU

extension EU {

    public struct ELI: Sendable, Hashable {

        public let template: Template

        public let components: Components

        public init(template: Template, components: Components) throws(Error) {
            let named = Set(template.names)
            for name in Component.Name.allCases where name != .subdivision {
                let present = components.has(name)
                if named.contains(name), !present {
                    throw .missing(name)
                }
                if !named.contains(name), present {
                    throw .unexpected(name)
                }
            }
            if !template.hasSubdivisions, !components.subdivisions.isEmpty {
                throw .unexpected(.subdivision)
            }
            self.template = template
            self.components = components
        }
    }
}

@available(*, deprecated, renamed: "EU.ELI")
public typealias ELI = EU.ELI
