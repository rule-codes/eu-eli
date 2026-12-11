extension EU.ELI.Union {

    @frozen public enum Version: Sendable, Hashable, CaseIterable {

        case corrigendumSequence

        case corrigendum

        case officialJournal

        case signature

        case consolidated

        case abstract
    }
}
