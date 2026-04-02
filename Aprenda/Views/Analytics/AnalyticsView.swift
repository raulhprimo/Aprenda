import SwiftUI
import SwiftData
import Charts

struct AnalyticsView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = AnalyticsViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Totals
                HStack(spacing: 10) {
                    DashStatCard(icon: "clock.fill", value: formatTime(viewModel.totalMinutes), label: "Total estudado", color: .blue)
                    DashStatCard(icon: "doc.text.fill", value: "\(viewModel.totalSessions)", label: "Sessões", color: .purple)
                }

                // Time per area (pie chart)
                if !viewModel.timePerArea.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Tempo por assunto")
                            .font(.subheadline.bold())
                            .foregroundStyle(DS.textPrimary)

                        Chart(viewModel.timePerArea) { item in
                            SectorMark(
                                angle: .value("Minutos", item.minutes),
                                innerRadius: .ratio(0.6),
                                angularInset: 2
                            )
                            .foregroundStyle(Color(hex: item.cor) ?? .gray)
                        }
                        .frame(height: 200)

                        ForEach(viewModel.timePerArea) { item in
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(Color(hex: item.cor) ?? .gray)
                                    .frame(width: 8, height: 8)
                                Text(item.nome)
                                    .font(.caption)
                                    .foregroundStyle(DS.textPrimary)
                                Spacer()
                                Text("\(item.minutes)min")
                                    .font(.caption)
                                    .foregroundStyle(DS.textTertiary)
                            }
                        }
                    }
                    .padding(16)
                    .background(DS.surfaceBg)
                    .overlay(RoundedRectangle(cornerRadius: DS.radiusXl).stroke(DS.border))
                    .cornerRadius(DS.radiusXl)
                }

                // Sessions per week (bar chart)
                if !viewModel.sessionsPerWeek.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Sessões por semana")
                            .font(.subheadline.bold())
                            .foregroundStyle(DS.textPrimary)

                        Chart(viewModel.sessionsPerWeek) { item in
                            BarMark(
                                x: .value("Semana", item.weekLabel),
                                y: .value("Sessões", item.count)
                            )
                            .foregroundStyle(appState.accent)
                            .cornerRadius(4)
                        }
                        .chartYAxis {
                            AxisMarks(position: .leading) { _ in
                                AxisValueLabel().foregroundStyle(DS.textTertiary)
                            }
                        }
                        .chartXAxis {
                            AxisMarks { _ in
                                AxisValueLabel().foregroundStyle(DS.textTertiary)
                            }
                        }
                        .frame(height: 180)
                    }
                    .padding(16)
                    .background(DS.surfaceBg)
                    .overlay(RoundedRectangle(cornerRadius: DS.radiusXl).stroke(DS.border))
                    .cornerRadius(DS.radiusXl)
                }

                // Flashcard stats
                VStack(alignment: .leading, spacing: 12) {
                    Text("Flashcards")
                        .font(.subheadline.bold())
                        .foregroundStyle(DS.textPrimary)

                    HStack(spacing: 8) {
                        FlashcardStatBox(value: viewModel.flashcardStats.total, label: "Total", color: DS.textPrimary)
                        FlashcardStatBox(value: viewModel.flashcardStats.newCount, label: "Novos", color: .blue)
                        FlashcardStatBox(value: viewModel.flashcardStats.learningCount, label: "Aprendendo", color: .orange)
                        FlashcardStatBox(value: viewModel.flashcardStats.reviewCount, label: "Revisão", color: DS.success)
                    }

                    HStack {
                        Text("Taxa de acerto")
                            .font(.caption)
                            .foregroundStyle(DS.textSecondary)
                        Spacer()
                        Text("\(Int(viewModel.flashcardStats.successRate * 100))%")
                            .font(.headline)
                            .foregroundStyle(appState.accent)
                    }
                }
                .padding(16)
                .background(DS.surfaceBg)
                .overlay(RoundedRectangle(cornerRadius: DS.radiusXl).stroke(DS.border))
                .cornerRadius(DS.radiusXl)
            }
            .padding()
        }
        .background(DS.bg)
        .navigationTitle("Analytics")
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear { viewModel.loadData(context: modelContext) }
    }

    private func formatTime(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes)min" }
        let h = minutes / 60
        let m = minutes % 60
        return m > 0 ? "\(h)h\(m)m" : "\(h)h"
    }
}

struct FlashcardStatBox: View {
    let value: Int
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(.title3.bold())
                .foregroundStyle(color)
            Text(label)
                .font(.system(size: 9))
                .foregroundStyle(DS.textTertiary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    NavigationStack { AnalyticsView() }
        .environmentObject(AppState())
        .modelContainer(for: [Sessao.self, Flashcard.self, FlashcardReview.self, Area.self])
}
