import Foundation
import SwiftData

@Model
final class FlashcardReview {
    @Attribute(.unique) var id: UUID
    var flashcard: Flashcard?
    var rating: Int // FSRSRating raw value
    var reviewedAt: Date

    init(flashcard: Flashcard? = nil, rating: FSRSRating) {
        self.id = UUID()
        self.flashcard = flashcard
        self.rating = rating.rawValue
        self.reviewedAt = Date()
    }

    var ratingEnum: FSRSRating {
        FSRSRating(rawValue: rating) ?? .good
    }
}
