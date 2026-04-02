import SwiftUI
import SwiftData

struct DashboardView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = DashboardViewModel()

    @Query(filter: #Predicate<PerfilAprendiz> { $0.chave == "nome" })
    private var nomeEntries: [PerfilAprendiz]

    private var nomeUsuario: String {
        nomeEntries.first?.valor ?? "Raul"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Welcome header
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Olá, \(nomeUsuario)! 👋")
                                .font(.title2.bold())
                                .foregroundStyle(DS.textPrimary)

                            Text(Date().formatted(as: "EEEE, d 'de' MMMM"))
                                .font(.caption)
                                .foregroundStyle(DS.textSecondary)
                        }

                        Spacer()

                        // Avatar
                        ZStack {
                            RoundedRectangle(cornerRadius: DS.radius2xl)
                                .fill(appState.accentDimmed)
                                .frame(width: 56, height: 56)
                            Text(String(nomeUsuario.prefix(1)).uppercased())
                                .font(.title2.bold())
                                .foregroundStyle(appState.accent)
                        }
                    }

                    // Stats
                    HStack(spacing: 10) {
                        DashStatCard(
                            icon: "flame.fill",
                            value: "\(viewModel.streak)",
                            label: "Streak",
                            color: .orange
                        )
                        DashStatCard(
                            icon: "clock.fill",
                            value: formatTime(viewModel.weeklyMinutes),
                            label: "Esta semana",
                            color: .blue
                        )
                        DashStatCard(
                            icon: "rectangle.stack.fill",
                            value: "\(viewModel.flashcardsDue)",
                            label: "Para revisar",
                            color: appState.accent
                        )
                    }

                    // Activity graph
                    ActivityHeatmapView(data: viewModel.activityData, accent: appState.accent)

                    // Areas progress
                    if !viewModel.areas.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Seus assuntos")
                                .font(.subheadline.bold())
                                .foregroundStyle(DS.textPrimary)

                            ForEach(viewModel.areas) { area in
                                HStack(spacing: 10) {
                                    Circle()
                                        .fill(area.corUI)
                                        .frame(width: 8, height: 8)

                                    Text(area.nome)
                                        .font(.subheadline)
                                        .foregroundStyle(DS.textPrimary)

                                    Spacer()

                                    ProgressView(value: area.progresso)
                                        .tint(area.corUI)
                                        .frame(width: 80)

                                    Text("\(Int(area.progresso * 100))%")
                                        .font(.caption2.bold())
                                        .foregroundStyle(DS.textTertiary)
                                        .frame(width: 32)
                                }
                            }
                        }
                        .padding(16)
                        .background(DS.surfaceBg)
                        .cornerRadius(DS.radiusXl)
                    }

                    // Recent sessions
                    if !viewModel.recentSessions.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Sessões recentes")
                                .font(.subheadline.bold())
                                .foregroundStyle(DS.textPrimary)

                            ForEach(viewModel.recentSessions) { sessao in
                                HStack(spacing: 10) {
                                    if let area = sessao.area {
                                        Circle()
                                            .fill(area.corUI)
                                            .frame(width: 8, height: 8)
                                    }

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(sessao.topico?.nome ?? sessao.area?.nome ?? "Sessão")
                                            .font(.subheadline)
                                            .foregroundStyle(DS.textPrimary)

                                        Text("\(sessao.duracaoMin)min · \(sessao.pomodorosCompletos) pomodoros")
                                            .font(.caption2)
                                            .foregroundStyle(DS.textTertiary)
                                    }

                                    Spacer()

                                    Text(sessao.criadaEm.timeAgoShort())
                                        .font(.caption2)
                                        .foregroundStyle(DS.textTertiary)
                                }
                            }
                        }
                        .padding(16)
                        .background(DS.surfaceBg)
                        .cornerRadius(DS.radiusXl)
                    }

                    // Empty state
                    if viewModel.areas.isEmpty && viewModel.recentSessions.isEmpty {
                        VStack(spacing: 16) {
                            Spacer().frame(height: 20)

                            Image(systemName: "sparkles")
                                .font(.system(size: 44))
                                .foregroundStyle(appState.accent)

                            Text("Comece sua jornada!")
                                .font(.title3.bold())
                                .foregroundStyle(DS.textPrimary)

                            Text("Adicione um assunto na aba Aprender\ne comece sua primeira sessão de estudo.")
                                .multilineTextAlignment(.center)
                                .font(.subheadline)
                                .foregroundStyle(DS.textSecondary)
                        }
                        .padding(32)
                    }
                }
                .padding()
            }
            .background(DS.bg)
            .navigationTitle("Aprenda")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .onAppear {
            viewModel.loadData(context: modelContext)
        }
    }

    private func formatTime(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes)min" }
        let h = minutes / 60
        let m = minutes % 60
        return m > 0 ? "\(h)h\(m)m" : "\(h)h"
    }
}

// MARK: - Dashboard Stat Card

struct DashStatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)

            Text(value)
                .font(.title3.bold())
                .foregroundStyle(DS.textPrimary)

            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(DS.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(DS.surfaceBg)
        .overlay(
            RoundedRectangle(cornerRadius: DS.radiusXl)
                .stroke(DS.border, lineWidth: 1)
        )
        .cornerRadius(DS.radiusXl)
    }
}

#Preview {
    DashboardView()
        .environmentObject(AppState())
        .modelContainer(for: [Sessao.self, Area.self, Flashcard.self, PerfilAprendiz.self])
}
