import SwiftUI
import SwiftData

struct AreaTimeData: Identifiable {
    let id = UUID()
    let nome: String
    let cor: String
    let minutes: Int
}

struct WeekSessionData: Identifiable {
    let id = UUID()
    let weekLabel: String
    let count: Int
}

struct FlashcardStats {
    let total: Int
    let newCount: Int
    let learningCount: Int
    let reviewCount: Int
    let successRate: Double
}

@MainActor
class AnalyticsViewModel: ObservableObject {
    @Published var timePerArea: [AreaTimeData] = []
    @Published var sessionsPerWeek: [WeekSessionData] = []
    @Published var flashcardStats = FlashcardStats(total: 0, newCount: 0, learningCount: 0, reviewCount: 0, successRate: 0)
    @Published var totalMinutes: Int = 0
    @Published var totalSessions: Int = 0

    func loadData(context: ModelContext) {
        loadTimePerArea(context: context)
        loadSessionsPerWeek(context: context)
        loadFlashcardStats(context: context)
        loadTotals(context: context)
    }

    private func loadTimePerArea(context: ModelContext) {
        let descriptor = FetchDescriptor<Area>(predicate: #Predicate { $0.ativa == true })
        guard let areas = try? context.fetch(descriptor) else { return }

        timePerArea = areas.compactMap { area in
            let minutes = area.sessoes.reduce(0) { $0 + $1.duracaoMin }
            guard minutes > 0 else { return nil }
            return AreaTimeData(nome: area.nome, cor: area.cor, minutes: minutes)
        }.sorted { $0.minutes > $1.minutes }
    }

    private func loadSessionsPerWeek(context: ModelContext) {
        let descriptor = FetchDescriptor<Sessao>(sortBy: [SortDescriptor(\.criadaEm)])
        guard let sessoes = try? context.fetch(descriptor) else { return }

        let calendar = Calendar.current
        var weekMap: [Int: Int] = [:]

        for sessao in sessoes {
            let week = calendar.component(.weekOfYear, from: sessao.criadaEm)
            weekMap[week, default: 0] += 1
        }

        sessionsPerWeek = weekMap.sorted { $0.key < $1.key }.suffix(8).map {
            WeekSessionData(weekLabel: "S\($0.key)", count: $0.value)
        }
    }

    private func loadFlashcardStats(context: ModelContext) {
        let descriptor = FetchDescriptor<Flashcard>()
        guard let cards = try? context.fetch(descriptor) else { return }

        let total = cards.count
        let newCount = cards.filter { $0.state == FSRSState.new.rawValue }.count
        let learningCount = cards.filter { $0.state == FSRSState.learning.rawValue || $0.state == FSRSState.relearning.rawValue }.count
        let reviewCount = cards.filter { $0.state == FSRSState.review.rawValue }.count

        let reviewDescriptor = FetchDescriptor<FlashcardReview>()
        let reviews = (try? context.fetch(reviewDescriptor)) ?? []
        let goodOrBetter = reviews.filter { $0.rating >= FSRSRating.good.rawValue }.count
        let rate = reviews.isEmpty ? 0 : Double(goodOrBetter) / Double(reviews.count)

        flashcardStats = FlashcardStats(
            total: total,
            newCount: newCount,
            learningCount: learningCount,
            reviewCount: reviewCount,
            successRate: rate
        )
    }

    private func loadTotals(context: ModelContext) {
        let descriptor = FetchDescriptor<Sessao>()
        guard let sessoes = try? context.fetch(descriptor) else { return }
        totalSessions = sessoes.count
        totalMinutes = sessoes.reduce(0) { $0 + $1.duracaoMin }
    }
}
