import Foundation
import SwiftData

enum FSRSState: Int, Codable {
    case new = 0
    case learning = 1
    case review = 2
    case relearning = 3

    var label: String {
        switch self {
        case .new: return "Novo"
        case .learning: return "Aprendendo"
        case .review: return "Revisão"
        case .relearning: return "Reaprendendo"
        }
    }
}

enum FSRSRating: Int, Codable, CaseIterable {
    case again = 1
    case hard = 2
    case good = 3
    case easy = 4

    var label: String {
        switch self {
        case .again: return "De novo"
        case .hard: return "Difícil"
        case .good: return "Bom"
        case .easy: return "Fácil"
        }
    }

    var color: String {
        switch self {
        case .again: return "red"
        case .hard: return "orange"
        case .good: return "blue"
        case .easy: return "green"
        }
    }
}

@Model
final class Flashcard {
    @Attribute(.unique) var id: UUID
    var topico: Topico?
    var area: Area?
    var sessaoId: UUID?
    var frente: String
    var verso: String

    // FSRS fields
    var due: Date
    var stability: Double
    var difficulty: Double
    var elapsedDays: Double
    var scheduledDays: Double
    var reps: Int
    var lapses: Int
    var state: Int // FSRSState raw value
    var lastReview: Date?

    var criadoEm: Date

    @Relationship(deleteRule: .cascade, inverse: \FlashcardReview.flashcard)
    var reviews: [FlashcardReview]

    init(
        frente: String,
        verso: String,
        topico: Topico? = nil,
        area: Area? = nil,
        sessaoId: UUID? = nil
    ) {
        self.id = UUID()
        self.frente = frente
        self.verso = verso
        self.topico = topico
        self.area = area
        self.sessaoId = sessaoId
        self.due = Date()
        self.stability = 0
        self.difficulty = 0
        self.elapsedDays = 0
        self.scheduledDays = 0
        self.reps = 0
        self.lapses = 0
        self.state = FSRSState.new.rawValue
        self.lastReview = nil
        self.criadoEm = Date()
        self.reviews = []
    }

    var fsrsState: FSRSState {
        FSRSState(rawValue: state) ?? .new
    }

    var isDue: Bool {
        due <= Date()
    }
}
