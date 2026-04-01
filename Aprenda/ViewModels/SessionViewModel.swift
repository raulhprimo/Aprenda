import SwiftUI
import SwiftData
import Combine

enum TimerState {
    case idle
    case focus
    case breakTime
    case done
}

@MainActor
class SessionViewModel: ObservableObject {
    @Published var selectedArea: Area?
    @Published var selectedTopico: Topico?
    @Published var timerState: TimerState = .idle
    @Published var timeRemaining: Int = 25 * 60
    @Published var totalFocusTime: Int = 0
    @Published var pomodorosCompleted: Int = 0
    @Published var notes: String = ""
    @Published var focusDuration: Int = 25 // minutes

    private var timer: Timer?
    private var sessionStartTime: Date?

    let focusOptions = [15, 20, 25, 30, 45, 60]

    var timeString: String {
        let minutes = timeRemaining / 60
        let seconds = timeRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var progress: Double {
        let total = (timerState == .breakTime ? 5 : focusDuration) * 60
        guard total > 0 else { return 0 }
        return 1.0 - Double(timeRemaining) / Double(total)
    }

    func startFocus() {
        timerState = .focus
        timeRemaining = focusDuration * 60
        sessionStartTime = Date()
        startTimer()
        HapticsService.medium()
        NotificationService.shared.schedulePomodoroEnd(minutes: focusDuration)
    }

    func startBreak() {
        timerState = .breakTime
        timeRemaining = 5 * 60
        startTimer()
        HapticsService.light()
        NotificationService.shared.scheduleBreakEnd()
    }

    func pause() {
        timer?.invalidate()
        timer = nil
    }

    func resume() {
        startTimer()
    }

    func reset() {
        timer?.invalidate()
        timer = nil
        timerState = .idle
        timeRemaining = focusDuration * 60
        totalFocusTime = 0
        pomodorosCompleted = 0
        notes = ""
        sessionStartTime = nil
    }

    func saveSession(context: ModelContext) -> Sessao? {
        guard let area = selectedArea else { return nil }

        let sessao = Sessao(
            topico: selectedTopico,
            area: area,
            duracaoMin: totalFocusTime / 60,
            notasMd: notes.isEmpty ? nil : notes,
            pomodorosCompletos: pomodorosCompleted
        )

        context.insert(sessao)

        // Update topic status if needed
        if let topico = selectedTopico, topico.status == .naoIniciado {
            topico.status = .emAndamento
        }

        try? context.save()
        HapticsService.success()
        return sessao
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
    }

    private func tick() {
        guard timeRemaining > 0 else {
            timer?.invalidate()
            handleTimerEnd()
            return
        }
        timeRemaining -= 1
        if timerState == .focus {
            totalFocusTime += 1
        }
    }

    private func handleTimerEnd() {
        switch timerState {
        case .focus:
            pomodorosCompleted += 1
            timerState = .done
            HapticsService.success()
        case .breakTime:
            timerState = .done
            HapticsService.warning()
        default:
            break
        }
    }
}
