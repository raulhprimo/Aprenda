import SwiftUI
import SwiftData

@MainActor
class ReviewViewModel: ObservableObject {
    @Published var cards: [Flashcard] = []
    @Published var currentIndex: Int = 0
    @Published var isFlipped: Bool = false
    @Published var reviewedCount: Int = 0
    @Published var isComplete: Bool = false

    private let fsrs = FSRSEngine()

    var currentCard: Flashcard? {
        guard currentIndex < cards.count else { return nil }
        return cards[currentIndex]
    }

    var remaining: Int {
        max(0, cards.count - currentIndex)
    }

    var progressValue: Double {
        guard !cards.isEmpty else { return 0 }
        return Double(currentIndex) / Double(cards.count)
    }

    func loadDueCards(context: ModelContext) {
        let now = Date()
        let descriptor = FetchDescriptor<Flashcard>(
            predicate: #Predicate { $0.due <= now },
            sortBy: [SortDescriptor(\.due)]
        )
        cards = (try? context.fetch(descriptor)) ?? []
        currentIndex = 0
        isFlipped = false
        reviewedCount = 0
        isComplete = cards.isEmpty
    }

    func flip() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            isFlipped = true
        }
        HapticsService.light()
    }

    func rate(_ rating: FSRSRating, context: ModelContext) {
        guard let card = currentCard else { return }

        // Apply FSRS
        let result = fsrs.schedule(card: card, rating: rating)
        card.due = result.due
        card.stability = result.stability
        card.difficulty = result.difficulty
        card.elapsedDays = result.elapsedDays
        card.scheduledDays = result.scheduledDays
        card.reps = result.reps
        card.lapses = result.lapses
        card.state = result.state.rawValue
        card.lastReview = result.lastReview

        // Save review
        let review = FlashcardReview(flashcard: card, rating: rating)
        context.insert(review)

        try? context.save()
        reviewedCount += 1

        // Haptics based on rating
        switch rating {
        case .again: HapticsService.error()
        case .hard: HapticsService.warning()
        case .good: HapticsService.medium()
        case .easy: HapticsService.success()
        }

        // Next card
        withAnimation {
            isFlipped = false
            currentIndex += 1
            if currentIndex >= cards.count {
                isComplete = true
            }
        }
    }
}
