import SwiftUI
import SwiftData

struct AreaDetailView: View {
    @Bindable var area: Area
    @Environment(\.modelContext) private var modelContext
    @State private var newTopicoNome = ""
    @State private var showAddTopico = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    VStack(spacing: 12) {
                        Image(systemName: area.icone)
                            .font(.system(size: 40))
                            .foregroundStyle(area.corUI)

                        Text(area.nome)
                            .font(.title.bold())
                            .foregroundStyle(.white)

                        if !area.topicos.isEmpty {
                            HStack(spacing: 16) {
                                Label("\(area.topicos.count) tópicos", systemImage: "list.bullet")
                                Label("\(Int(area.progresso * 100))%", systemImage: "chart.bar.fill")
                            }
                            .font(.caption)
                            .foregroundStyle(.gray)

                            ProgressView(value: area.progresso)
                                .tint(area.corUI)
                                .padding(.horizontal, 40)
                        }
                    }
                    .padding(.top, 8)

                    // Topics
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Tópicos")
                                .font(.headline)
                                .foregroundStyle(.white)

                            Spacer()

                            Button {
                                showAddTopico.toggle()
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundStyle(area.corUI)
                            }
                        }

                        if area.topicosAtivos.isEmpty {
                            Text("Nenhum tópico ainda. Adicione um!")
                                .foregroundStyle(.gray)
                                .padding()
                        }

                        ForEach(area.topicosAtivos) { topico in
                            TopicoRow(topico: topico, areaColor: area.corUI)
                        }

                        if showAddTopico {
                            HStack {
                                TextField("Nome do tópico", text: $newTopicoNome)
                                    .textFieldStyle(.plain)
                                    .padding(10)
                                    .background(Color.white.opacity(0.08))
                                    .cornerRadius(8)
                                    .foregroundStyle(.white)

                                Button {
                                    addTopico()
                                } label: {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.title2)
                                        .foregroundStyle(Color(hex: "#84cc16")!)
                                }
                                .disabled(newTopicoNome.isEmpty)
                            }
                        }
                    }
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(16)

                    // Stats
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Estatísticas")
                            .font(.headline)
                            .foregroundStyle(.white)

                        HStack(spacing: 16) {
                            MiniStat(
                                icon: "clock.fill",
                                value: "\(area.sessoes.reduce(0) { $0 + $1.duracaoMin })min",
                                label: "Estudado"
                            )
                            MiniStat(
                                icon: "rectangle.stack.fill",
                                value: "\(area.flashcards.count)",
                                label: "Flashcards"
                            )
                            MiniStat(
                                icon: "doc.text.fill",
                                value: "\(area.sessoes.count)",
                                label: "Sessões"
                            )
                        }
                    }
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(16)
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
        HStack(spacing: 12) {
            Button {
                cycleStatus()
            } label: {
                Image(systemName: topico.status.icon)
                    .foregroundStyle(statusColor)
                    .frame(width: 24)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(topico.nome)
                    .foregroundStyle(.white)

                if let desc = topico.descricao, !desc.isEmpty {
                    Text(desc)
                        .font(.caption)
                        .foregroundStyle(.gray)
                        .lineLimit(1)
                }
            }

            Spacer()

            Text(topico.status.label)
                .font(.caption2)
                .foregroundStyle(statusColor)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(statusColor.opacity(0.15))
                .cornerRadius(6)
        }
        .padding(12)
        .background(Color.white.opacity(0.03))
        .cornerRadius(10)
    }

    private var statusColor: Color {
        switch topico.status {
        case .naoIniciado: return .gray
        case .emAndamento: return .blue
        case .revisando: return .orange
        case .dominado: return .green
        }
    }

    private func cycleStatus() {
        let allStatuses = StatusTopico.allCases
        if let idx = allStatuses.firstIndex(of: topico.status) {
            let next = allStatuses[(idx + 1) % allStatuses.count]
            topico.status = next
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
        VStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundStyle(.gray)
            Text(value)
                .font(.headline)
                .foregroundStyle(.white)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.gray)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    NavigationStack {
        AreaDetailView(area: Area(codigo: "TEC", nome: "Tecnologia", cor: "#84cc16"))
    }
    .modelContainer(for: [Area.self, Topico.self, Sessao.self, Flashcard.self])
}
