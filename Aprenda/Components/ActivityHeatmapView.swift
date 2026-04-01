import SwiftUI

struct ActivityHeatmapView: View {
    let data: [Date: Int]
    private let weeks = 4
    private let daysPerWeek = 7

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Atividade")
                .font(.headline)
                .foregroundStyle(.white)

            let days = generateDays()

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 4) {
                // Weekday headers
                ForEach(["S", "T", "Q", "Q", "S", "S", "D"], id: \.self) { day in
                    Text(day)
                        .font(.caption2)
                        .foregroundStyle(.gray)
                        .frame(height: 14)
                }

                ForEach(days, id: \.self) { date in
                    let minutes = data[date.startOfDay] ?? 0
                    RoundedRectangle(cornerRadius: 3)
                        .fill(intensityColor(minutes: minutes))
                        .frame(height: 28)
                }
            }

            // Legend
            HStack(spacing: 4) {
                Text("Menos")
                    .font(.caption2)
                    .foregroundStyle(.gray)

                ForEach([0, 5, 15, 30, 60], id: \.self) { level in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(intensityColor(minutes: level))
                        .frame(width: 14, height: 14)
                }

                Text("Mais")
                    .font(.caption2)
                    .foregroundStyle(.gray)
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }

    private func generateDays() -> [Date] {
        let today = Date().startOfDay
        let totalDays = weeks * daysPerWeek
        return (0..<totalDays).reversed().map { today.daysAgo($0) }
    }

    private func intensityColor(minutes: Int) -> Color {
        switch minutes {
        case 0:
            return Color.white.opacity(0.05)
        case 1...10:
            return Color(hex: "#84cc16")!.opacity(0.2)
        case 11...25:
            return Color(hex: "#84cc16")!.opacity(0.4)
        case 26...50:
            return Color(hex: "#84cc16")!.opacity(0.65)
        default:
            return Color(hex: "#84cc16")!.opacity(0.9)
        }
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        ActivityHeatmapView(data: [
            Date(): 45,
            Date().daysAgo(1): 20,
            Date().daysAgo(3): 60,
            Date().daysAgo(5): 10,
            Date().daysAgo(8): 30,
        ])
        .padding()
    }
}
