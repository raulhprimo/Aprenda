import Foundation

/// Swift implementation of the FSRS (Free Spaced Repetition Scheduler) algorithm
/// Port of ts-fsrs for iOS
struct FSRSEngine {
    // Default parameters (FSRS-5)
    private let w: [Double] = [
        0.4072, 1.1829, 3.1262, 15.4722,
        7.2102, 0.5316, 1.0651, 0.0589,
        1.5330, 0.1544, 1.0339, 1.9395,
        0.1100, 0.2969, 2.2261, 0.2458,
        3.2042, 0.4171, 1.3550
    ]

    private let decay: Double = -0.5
    private let factor: Double // = 19/81 ≈ 0.9 ^ (1/decay) - 1
    private let requestRetention: Double = 0.9
    private let enableFuzz: Bool = true

    init() {
        self.factor = pow(0.9, 1.0 / decay) - 1
    }

    struct SchedulingResult {
        let due: Date
        let stability: Double
        let difficulty: Double
        let elapsedDays: Double
        let scheduledDays: Double
        let reps: Int
        let lapses: Int
        let state: FSRSState
        let lastReview: Date
    }

    func schedule(card: Flashcard, rating: FSRSRating, now: Date = Date()) -> SchedulingResult {
        let currentState = card.fsrsState
        let elapsedDays: Double

        if let lastReview = card.lastReview {
            elapsedDays = max(0, now.timeIntervalSince(lastReview) / 86400.0)
        } else {
            elapsedDays = 0
        }

        var newStability = card.stability
        var newDifficulty = card.difficulty
        var newState = currentState
        var newLapses = card.lapses
        var newReps = card.reps + 1
        var scheduledDays: Double = 0

        switch currentState {
        case .new:
            // Initialize
            newDifficulty = initDifficulty(rating: rating)
            newStability = initStability(rating: rating)

            switch rating {
            case .again:
                newState = .learning
                scheduledDays = 0.00694 // ~10 minutes
            case .hard:
                newState = .learning
                scheduledDays = 0.00694 * 2 // ~20 minutes
            case .good:
                newState = .learning
                scheduledDays = nextInterval(stability: newStability)
            case .easy:
                newState = .review
                scheduledDays = nextInterval(stability: newStability)
            }

        case .learning, .relearning:
            switch rating {
            case .again:
                newState = currentState == .learning ? .learning : .relearning
                newDifficulty = nextDifficulty(d: card.difficulty, rating: rating)
                newStability = shortTermStability(s: card.stability, rating: rating)
                scheduledDays = 0.00694
            case .hard:
                newState = currentState
                newDifficulty = nextDifficulty(d: card.difficulty, rating: rating)
                newStability = shortTermStability(s: card.stability, rating: rating)
                scheduledDays = 0.01389 // ~20 min
            case .good:
                newState = .review
                newDifficulty = nextDifficulty(d: card.difficulty, rating: rating)
                newStability = shortTermStability(s: card.stability, rating: rating)
                scheduledDays = nextInterval(stability: newStability)
            case .easy:
                newState = .review
                newDifficulty = nextDifficulty(d: card.difficulty, rating: rating)
                newStability = shortTermStability(s: card.stability, rating: rating)
                scheduledDays = max(nextInterval(stability: newStability), 1)
            }

        case .review:
            newDifficulty = nextDifficulty(d: card.difficulty, rating: rating)
            let retrievability = forgettingCurve(elapsedDays: elapsedDays, stability: card.stability)

            switch rating {
            case .again:
                newState = .relearning
                newLapses += 1
                newStability = nextForgetStability(
                    d: newDifficulty, s: card.stability, r: retrievability
                )
                scheduledDays = 0.00694
            case .hard:
                newState = .review
                newStability = nextRecallStability(
                    d: newDifficulty, s: card.stability, r: retrievability, rating: rating
                )
                scheduledDays = nextInterval(stability: newStability)
            case .good:
                newState = .review
                newStability = nextRecallStability(
                    d: newDifficulty, s: card.stability, r: retrievability, rating: rating
                )
                scheduledDays = nextInterval(stability: newStability)
            case .easy:
                newState = .review
                newStability = nextRecallStability(
                    d: newDifficulty, s: card.stability, r: retrievability, rating: rating
                )
                scheduledDays = nextInterval(stability: newStability)
            }
        }

        // Apply fuzz
        if enableFuzz && scheduledDays >= 2.5 {
            scheduledDays = fuzz(interval: scheduledDays)
        }

        let due = Calendar.current.date(byAdding: .second, value: Int(scheduledDays * 86400), to: now)!

        return SchedulingResult(
            due: due,
            stability: max(newStability, 0.01),
            difficulty: clampDifficulty(newDifficulty),
            elapsedDays: elapsedDays,
            scheduledDays: scheduledDays,
            reps: newReps,
            lapses: newLapses,
            state: newState,
            lastReview: now
        )
    }

    // MARK: - Private helpers

    private func initStability(rating: FSRSRating) -> Double {
        return max(w[rating.rawValue - 1], 0.01)
    }

    private func initDifficulty(rating: FSRSRating) -> Double {
        let d = w[4] - exp(Double(rating.rawValue - 1) * w[5]) + 1
        return clampDifficulty(d)
    }

    private func nextDifficulty(d: Double, rating: FSRSRating) -> Double {
        let delta = -(w[6] * (Double(rating.rawValue) - 3))
        let newD = d + delta * meanReversion(initial: w[4], current: d)
        return clampDifficulty(newD)
    }

    private func meanReversion(initial: Double, current: Double) -> Double {
        return w[7] * initial + (1 - w[7]) * current
    }

    private func shortTermStability(s: Double, rating: FSRSRating) -> Double {
        return s * exp(w[17] * (Double(rating.rawValue) - 3 + w[18]))
    }

    private func forgettingCurve(elapsedDays: Double, stability: Double) -> Double {
        guard stability > 0 else { return 0 }
        return pow(1 + factor * elapsedDays / stability, decay)
    }

    private func nextInterval(stability: Double) -> Double {
        return max(1, stability / factor * (pow(requestRetention, 1.0 / decay) - 1))
    }

    private func nextRecallStability(d: Double, s: Double, r: Double, rating: FSRSRating) -> Double {
        let hardPenalty = rating == .hard ? w[15] : 1.0
        let easyBonus = rating == .easy ? w[16] : 1.0
        return s * (1 + exp(w[8]) * (11 - d) * pow(s, -w[9]) * (exp((1 - r) * w[10]) - 1) * hardPenalty * easyBonus)
    }

    private func nextForgetStability(d: Double, s: Double, r: Double) -> Double {
        return w[11] * pow(d, -w[12]) * (pow(s + 1, w[13]) - 1) * exp((1 - r) * w[14])
    }

    private func clampDifficulty(_ d: Double) -> Double {
        return min(max(d, 1), 10)
    }

    private func fuzz(interval: Double) -> Double {
        let fuzzFactor = Double.random(in: 0.95...1.05)
        return max(1, round(interval * fuzzFactor))
    }
}
