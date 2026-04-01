import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = DashboardViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Stats row
                    HStack(spacing: 12) {
                        StatCard(
                            icon: "flame.fill",
                            value: "\(viewModel.streak)",
                            label: "Streak",
                            color: .orange
                        )
                        StatCard(
                            icon: "clock.fill",
                            value: "\(viewModel.weeklyMinutes)min",
                            label: "Esta semana",
                            color: .blue
                        )
                        StatCard(
                            icon: "rectangle.stack.fill",
                            value: "\(viewModel.flashcardsDue)",
                            label: "Para revisar",
                            color: .purple
                        )
                    }

                    // Activity heatmap
                    ActivityHeatmapView(data: viewModel.activityData)

                    // Areas progress
                    if !viewModel.areas.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Seus assuntos")
                                .font(.headline)
                                .foregroundStyle(.white)

                            ForEach(viewModel.areas) { area in
                                AreaProgressRow(area: area)
                            }
                        }
                        .padding()
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(16)
                    }

                    // Recent sessions
                    if !viewModel.recentSessions.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Sessões recentes")
                                .font(.headline)
                                .foregroundStyle(.white)

                            ForEach(viewModel.recentSessions) { sessao in
                                RecentSessionRow(sessao: sessao)
                            }
                        }
                        .padding()
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(16)
                    }

                    // Empty state
                    if viewModel.areas.isEmpty && viewModel.recentSessions.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 48))
                                .foregroundStyle(Color(hex: "#84cc16")!)

                            Text("Comece sua jornada!")
                                .font(.title2.bold())
                                .foregroundStyle(.white)

                            Text("Adicione um assunto na aba Aprender\ne comece sua primeira sessão de estudo.")
                                .multilineTextAlignment(.center)
                                .foregroundStyle(.gray)
                        }
                        .padding(40)
                    }
                }
                .padding()
            }
            .background(Color.black)
            .navigationTitle("Aprenda")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .onAppear {
            viewModel.loadData(context: modelContext)
        }
    }
}

// MARK: - Subcomponents

struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            Text(value)
                .font(.title3.bold())
                .foregroundStyle(.white)

            Text(label)
                .font(.caption2)
                .foregroundStyle(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
    }
}

struct AreaProgressRow: View {
    let area: Area

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: area.icone)
                .foregroundStyle(area.corUI)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 4) {
                Text(area.nome)
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)

                ProgressView(value: area.progresso)
                    .tint(area.corUI)
            }

            Text("\(Int(area.progresso * 100))%")
                .font(.caption.bold())
                .foregroundStyle(.gray)
        }
    }
}

struct RecentSessionRow: View {
    let sessao: Sessao

    var body: some View {
        HStack(spacing: 12) {
            if let area = sessao.area {
                Circle()
                    .fill(area.corUI)
                    .frame(width: 8, height: 8)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(sessao.topico?.nome ?? sessao.area?.nome ?? "Sessão")
                    .font(.subheadline)
                    .foregroundStyle(.white)

                Text("\(sessao.duracaoMin)min · \(sessao.pomodorosCompletos) pomodoros")
                    .font(.caption)
                    .foregroundStyle(.gray)
            }

            Spacer()

            Text(sessao.criadaEm.timeAgoShort())
                .font(.caption)
                .foregroundStyle(.gray)
        }
    }
}

#Preview {
    DashboardView()
        .modelContainer(for: [Sessao.self, Area.self, Flashcard.self])
}
