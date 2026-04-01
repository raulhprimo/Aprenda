import SwiftUI

struct PomodoroTimerView: View {
    let timeString: String
    let progress: Double
    let isBreak: Bool

    var body: some View {
        ZStack {
            // Background circle
            Circle()
                .stroke(Color.white.opacity(0.08), lineWidth: 10)

            // Progress circle
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    isBreak
                        ? Color.cyan
                        : Color(hex: "#84cc16")!,
                    style: StrokeStyle(lineWidth: 10, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: progress)

            // Time
            VStack(spacing: 4) {
                Text(timeString)
                    .font(.system(size: 48, weight: .light, design: .monospaced))
                    .foregroundStyle(.white)

                Text(isBreak ? "PAUSA" : "FOCO")
                    .font(.caption.bold())
                    .tracking(4)
                    .foregroundStyle(.gray)
            }
        }
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        PomodoroTimerView(timeString: "24:37", progress: 0.65, isBreak: false)
            .frame(width: 260, height: 260)
    }
}
