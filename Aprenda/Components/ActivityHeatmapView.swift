import SwiftUI

struct ActivityHeatmapView: View {
    let data: [Date: Int]
    var accent: Color = Color(hex: "#84cc16")!
    private let weeks = 4
    private let daysPerWeek = 7

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Atividade")
                .font(.subheadline.bold())
                .foregroundStyle(DS.textPrimary)

            let days = generateDays()

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 4) {
                // Weekday headers
                ForEach(["S", "T", "Q", "Q", "S", "S", "D"], id: \.self) { day in
                    Text(day)
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(DS.textTertiary)
                        .frame(height: 12)
                }

                ForEach(days, id: \.self) { date in
                    let minutes = data[date.startOfDay] ?? 0
                    RoundedRectangle(cornerRadius: 4)
                        .fill(intensityColor(minutes: minutes))
                        .frame(height: 28)
                }
            }

            // Legend
            HStack(spacing: 4) {
                Text("Menos")
                    .font(.system(size: 9))
                    .foregroundStyle(DS.textTertiary)

                ForEach([0, 5, 15, 30, 60], id: \.self) { level in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(intensityColor(minutes: level))
                        .frame(width: 12, height: 12)
                }

                Text("Mais")
                    .font(.system(size: 9))
                    .foregroundStyle(DS.textTertiary)
            }
        }
        .padding(16)
        .background(DS.surfaceBg)
        .overlay(
            RoundedRectangle(cornerRadius: DS.radiusXl)
                .stroke(DS.border, lineWidth: 1)
        )
        .cornerRadius(DS.radiusXl)
    }

    private func generateDays() -> [Date] {
        let today = Date().startOfDay
        let totalDays = weeks * daysPerWeek
        return (0..<totalDays).reversed().map { today.daysAgo($0) }
    }

    private func intensityColor(minutes: Int) -> Color {
        switch minutes {
        case 0:
            return Color(hex: "#27272a")!
        case 1...10:
            return accent.opacity(0.2)
        case 11...25:
            return accent.opacity(0.4)
        case 26...50:
            return accent.opacity(0.65)
        default:
            return accent.opacity(0.9)
        }
    }
}

#Preview {
    ZStack {
        DS.bg.ignoresSafeArea()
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
