import SwiftUI
import SwiftData

struct AreaDetailView: View {
    @Bindable var area: Area
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @State private var newTopicoNome = ""

    private var topicosReais: [Topico] {
        area.topicos.filter { $0.ordem >= 0 }.sorted { $0.ordem < $1.ordem }
    }

    var body: some View {
        ZStack {
            DS.bg.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    VStack(spacing: 10) {
                        Circle()
                            .fill(area.corUI)
                            .frame(width: 12, height: 12)

                        Text(area.nome)
                            .font(.title2.bold())
                            .foregroundStyle(DS.textPrimary)

                        if !topicosReais.isEmpty {
                            HStack(spacing: 16) {
                                Label("\(topicosReais.count) tópicos", systemImage: "list.bullet")
                                Label("\(Int(area.progresso * 100))%", systemImage: "chart.bar.fill")
                            }
                            .font(.caption)
                            .foregroundStyle(DS.textTertiary)

                            ProgressView(value: area.progresso)
                                .tint(area.corUI)
                                .padding(.horizontal, 40)
                        }
                    }
                    .padding(.top, 8)

                    // Topics
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Tópicos")
                            .font(.subheadline.bold())
                            .foregroundStyle(DS.textPrimary)

                        if topicosReais.isEmpty {
                            Text("Nenhum tópico ainda.")
                                .font(.caption)
                                .foregroundStyle(DS.textMuted)
                        }

                        ForEach(topicosReais) { topico in
                            TopicoRow(topico: topico, areaColor: area.corUI)
                        }

                        // Add topic
                        HStack(spacing: 8) {
                            TextField("Novo tópico...", text: $newTopicoNome)
                                .textFieldStyle(.plain)
                                .padding(10)
                                .background(Color(hex: "#27272a")!)
                                .cornerRadius(DS.radiusMd)
                                .foregroundStyle(DS.textPrimary)
                                .onSubmit { addTopico() }

                            Button { addTopico() } label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(appState.accent)
                            }
                            .disabled(newTopicoNome.trimmingCharacters(in: .whitespaces).isEmpty)
                        }
                    }
                    .padding(16)
                    .background(DS.surfaceBg)
                    .overlay(RoundedRectangle(cornerRadius: DS.radiusXl).stroke(DS.border))
                    .cornerRadius(DS.radiusXl)

                    // Stats
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Estatísticas")
                            .font(.subheadline.bold())
                            .foregroundStyle(DS.textPrimary)

                        HStack(spacing: 12) {
                            MiniStat(icon: "clock.fill", value: "\(area.sessoes.reduce(0) { $0 + $1.duracaoMin })min", label: "Estudado")
                            MiniStat(icon: "rectangle.stack.fill", value: "\(area.flashcards.count)", label: "Flashcards")
                            MiniStat(icon: "doc.text.fill", value: "\(area.sessoes.count)", label: "Sessões")
                        }
                    }
                    .padding(16)
                    .background(DS.surfaceBg)
                    .overlay(RoundedRectangle(cornerRadius: DS.radiusXl).stroke(DS.border))
                    .cornerRadius(DS.radiusXl)
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private func addTopico() {
        guard !newTopicoNome.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        let topico = Topico(
            nome: newTopicoNome.trimmingCharacters(in: .whitespaces),
            area: area,
            ordem: area.topicos.count
        )
        modelContext.insert(topico)
        try? modelContext.save()
        newTopicoNome = ""
        HapticsService.light()
    }
}

struct TopicoRow: View {
    @Bindable var topico: Topico
    let areaColor: Color
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        HStack(spacing: 10) {
            Button { cycleStatus() } label: {
                Image(systemName: topico.status.icon)
                    .font(.caption)
                    .foregroundStyle(statusColor)
                    .frame(width: 20)
            }

            Text(topico.nome)
                .font(.subheadline)
                .foregroundStyle(DS.textPrimary)

            Spacer()

            Text(topico.status.label)
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(statusColor)
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(statusColor.opacity(0.12))
                .cornerRadius(4)
        }
        .padding(10)
        .background(DS.surfaceBg)
        .cornerRadius(DS.radiusLg)
    }

    private var statusColor: Color {
        switch topico.status {
        case .naoIniciado: return .gray
        case .emAndamento: return Color(hex: "#6366f1")!
        case .revisando: return Color(hex: "#eab308")!
        case .dominado: return Color(hex: "#22c55e")!
        }
    }

    private func cycleStatus() {
        let all = StatusTopico.allCases
        if let idx = all.firstIndex(of: topico.status) {
            topico.status = all[(idx + 1) % all.count]
            try? modelContext.save()
            HapticsService.selection()
        }
    }
}

struct MiniStat: View {
    let icon: String
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(DS.textTertiary)
            Text(value)
                .font(.subheadline.bold())
                .foregroundStyle(DS.textPrimary)
            Text(label)
                .font(.system(size: 9))
                .foregroundStyle(DS.textTertiary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    NavigationStack {
        AreaDetailView(area: Area(codigo: "TEC", nome: "Tecnologia"))
    }
    .environmentObject(AppState())
    .modelContainer(for: [Area.self, Topico.self, Sessao.self, Flashcard.self])
}
