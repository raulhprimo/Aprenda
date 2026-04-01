import SwiftUI
import SwiftData

@MainActor
class DashboardViewModel: ObservableObject {
    @Published var streak: Int = 0
    @Published var weeklyMinutes: Int = 0
    @Published var flashcardsDue: Int = 0
    @Published var recentSessions: [Sessao] = []
    @Published var activityData: [Date: Int] = [:]
    @Published var areas: [Area] = []

    func loadData(context: ModelContext) {
        loadStreak(context: context)
        loadWeeklyMinutes(context: context)
        loadFlashcardsDue(context: context)
        loadRecentSessions(context: context)
        loadActivityData(context: context)
        loadAreas(context: context)
    }

    private func loadStreak(context: ModelContext) {
        let descriptor = FetchDescriptor<Sessao>(sortBy: [SortDescriptor(\.criadaEm, order: .reverse)])
        guard let sessoes = try? context.fetch(descriptor) else { return }

        var currentStreak = 0
        var checkDate = Date().startOfDay

        while true {
            let hasSession = sessoes.contains { Calendar.current.isDate($0.criadaEm, inSameDayAs: checkDate) }
            if hasSession {
                currentStreak += 1
                checkDate = checkDate.daysAgo(1)
            } else {
                break
            }
        }
        streak = currentStreak
    }

    private func loadWeeklyMinutes(context: ModelContext) {
        let sevenDaysAgo = Date().daysAgo(7)
        let descriptor = FetchDescriptor<Sessao>(
            predicate: #Predicate { $0.criadaEm >= sevenDaysAgo }
        )
        guard let sessoes = try? context.fetch(descriptor) else { return }
        weeklyMinutes = sessoes.reduce(0) { $0 + $1.duracaoMin }
    }

    private func loadFlashcardsDue(context: ModelContext) {
        let now = Date()
        let descriptor = FetchDescriptor<Flashcard>(
            predicate: #Predicate { $0.due <= now }
        )
        flashcardsDue = (try? context.fetchCount(descriptor)) ?? 0
    }

    private func loadRecentSessions(context: ModelContext) {
        var descriptor = FetchDescriptor<Sessao>(sortBy: [SortDescriptor(\.criadaEm, order: .reverse)])
        descriptor.fetchLimit = 5
        recentSessions = (try? context.fetch(descriptor)) ?? []
    }

    private func loadActivityData(context: ModelContext) {
        let startDate = Date().daysAgo(28)
        let descriptor = FetchDescriptor<Sessao>(
            predicate: #Predicate { $0.criadaEm >= startDate }
        )
        guard let sessoes = try? context.fetch(descriptor) else { return }

        var data: [Date: Int] = [:]
        for sessao in sessoes {
            let day = sessao.criadaEm.startOfDay
            data[day, default: 0] += sessao.duracaoMin
        }
        activityData = data
    }

    private func loadAreas(context: ModelContext) {
        let descriptor = FetchDescriptor<Area>(
            predicate: #Predicate { $0.ativa == true },
            sortBy: [SortDescriptor(\.nome)]
        )
        areas = (try? context.fetch(descriptor)) ?? []
    }
}
