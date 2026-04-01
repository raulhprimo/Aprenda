import SwiftUI
import SwiftData
import Charts

struct AnalyticsView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = AnalyticsViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Totals
                HStack(spacing: 12) {
                    StatCard(icon: "clock.fill", value: "\(viewModel.totalMinutes)min", label: "Total estudado", color: .blue)
                    StatCard(icon: "doc.text.fill", value: "\(viewModel.totalSessions)", label: "Sessões", color: .purple)
                }

                // Time per area chart
                if !viewModel.timePerArea.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Tempo por assunto")
                            .font(.headline)
                            .foregroundStyle(.white)

                        Chart(viewModel.timePerArea) { item in
                            SectorMark(
                                angle: .value("Minutos", item.minutes),
                                innerRadius: .ratio(0.6),
                                angularInset: 2
                            )
                            .foregroundStyle(Color(hex: item.cor) ?? .gray)
                            .annotation(position: .overlay) {
                                Text("\(item.minutes)m")
                                    .font(.caption2.bold())
                                    .foregroundStyle(.white)
                            }
                        }
                        .frame(height: 200)

                        ForEach(viewModel.timePerArea) { item in
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(Color(hex: item.cor) ?? .gray)
                                    .frame(width: 10, height: 10)
                                Text(item.nome)
                                    .foregroundStyle(.white)
                                Spacer()
                                Text("\(item.minutes)min")
                                    .foregroundStyle(.gray)
                            }
                            .font(.caption)
                        }
                    }
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(16)
                }

                // Sessions per week
                if !viewModel.sessionsPerWeek.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Sessões por semana")
                            .font(.headline)
                            .foregroundStyle(.white)

                        Chart(viewModel.sessionsPerWeek) { item in
                            BarMark(
                                x: .value("Semana", item.weekLabel),
                                y: .value("Sessões", item.count)
                            )
                            .foregroundStyle(Color(hex: "#84cc16")!)
                            .cornerRadius(4)
                        }
                        .chartYAxis {
                            AxisMarks(position: .leading) { _ in
                                AxisValueLabel()
                                    .foregroundStyle(.gray)
                            }
                        }
                        .chartXAxis {
                            AxisMarks { _ in
                                AxisValueLabel()
                                    .foregroundStyle(.gray)
                            }
                        }
                        .frame(height: 180)
                    }
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(16)
                }

                // Flashcard stats
                VStack(alignment: .leading, spacing: 12) {
                    Text("Flashcards")
                        .font(.headline)
                        .foregroundStyle(.white)

                    HStack(spacing: 12) {
                        FlashcardStatBox(value: viewModel.flashcardStats.total, label: "Total", color: .white)
                        FlashcardStatBox(value: viewModel.flashcardStats.newCount, label: "Novos", color: .blue)
                        FlashcardStatBox(value: viewModel.flashcardStats.learningCount, label: "Aprendendo", color: .orange)
                        FlashcardStatBox(value: viewModel.flashcardStats.reviewCount, label: "Revisão", color: .green)
                    }

                    HStack {
                        Text("Taxa de acerto")
                            .foregroundStyle(.gray)
                        Spacer()
                        Text("\(Int(viewModel.flashcardStats.successRate * 100))%")
                            .font(.headline)
                            .foregroundStyle(Color(hex: "#84cc16")!)
                    }
                }
                .padding()
                .background(Color.white.opacity(0.05))
                .cornerRadius(16)
            }
            .padding()
        }
        .background(Color.black)
        .navigationTitle("Analytics")
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear {
            viewModel.loadData(context: modelContext)
        }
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
                .font(.caption2)
                .foregroundStyle(.gray)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    NavigationStack {
        AnalyticsView()
    }
    .modelContainer(for: [Sessao.self, Flashcard.self, FlashcardReview.self, Area.self])
}
