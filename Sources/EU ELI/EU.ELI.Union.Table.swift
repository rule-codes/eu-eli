extension EU.ELI.Union {

    internal struct Table {

        internal let corrigendumSequence: Row

        internal let corrigendum: Row

        internal let officialJournal: Row

        internal let signature: Row

        internal let consolidated: Row

        internal let abstract: Row

        internal init(_ work: Work) {
            self.corrigendumSequence = Row(work, .corrigendumSequence)
            self.corrigendum = Row(work, .corrigendum)
            self.officialJournal = Row(work, .officialJournal)
            self.signature = Row(work, .signature)
            self.consolidated = Row(work, .consolidated)
            self.abstract = Row(work, .abstract)
        }
    }
}

extension EU.ELI.Union.Table {

    internal static let act = Self(.act)

    internal static let treaty = Self(.treaty)

    internal subscript(version: EU.ELI.Union.Version) -> Row {
        switch version {
        case .corrigendumSequence: corrigendumSequence
        case .corrigendum: corrigendum
        case .officialJournal: officialJournal
        case .signature: signature
        case .consolidated: consolidated
        case .abstract: abstract
        }
    }
}
