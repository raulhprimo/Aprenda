import SwiftUI
import SwiftData

struct LearnView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = LearnViewModel()
    @State private var showCreateForm = false

    var body: some View {
        NavigationStack {
            ZStack {
                DS.bg.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        // Page header
                        PageHeader(
                            icon: "plus.circle.fill",
                            iconColor: Color(hex: "#818cf8")!,
                            title: "O que você quer aprender?",
                            subtitle: "Adicione qualquer assunto que queira dominar. Sem limites, sem matérias pré-definidas."
                        )

                        if viewModel.areas.isEmpty && !showCreateForm {
                            // Show form immediately when no subjects
                            AssuntoCreateForm(viewModel: viewModel, isVisible: .constant(true))
                        } else {
                            // Subject list
                            ForEach(viewModel.areas) { area in
                                AssuntoCard(area: area, viewModel: viewModel)
                            }

                            // Create form or button
                            if showCreateForm {
                                AssuntoCreateForm(viewModel: viewModel, isVisible: $showCreateForm)
                            } else {
                                AddSubjectButton { showCreateForm = true }
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Aprender")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .onAppear {
            viewModel.loadAreas(context: modelContext)
        }
    }
}

// MARK: - Page Header

struct PageHeader: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundStyle(iconColor)
                Text(title)
                    .font(.title3.bold())
                    .foregroundStyle(DS.textPrimary)
            }
            Text(subtitle)
                .font(.caption)
                .foregroundStyle(DS.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 8)
    }
}

// MARK: - Assunto Card (matches web's expandable card)

struct AssuntoCard: View {
    @Bindable var area: Area
    @ObservedObject var viewModel: LearnViewModel
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext

    @State private var isExpanded = false
    @State private var isEditing = false
    @State private var editNome = ""
    @State private var editDescricao = ""
    @State private var newTopicoNome = ""
    @State private var roadmapGenerating = false

    private var meta: Topico? {
        area.topicos.first { $0.ordem < 0 }
    }

    private var topicosReais: [Topico] {
        area.topicos.filter { $0.ordem >= 0 }.sorted { $0.ordem < $1.ordem }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header (always visible)
            Button {
                withAnimation(.spring(response: 0.3)) { isExpanded.toggle() }
            } label: {
                HStack(spacing: 10) {
                    // Color dot
                    Circle()
                        .fill(area.corUI)
                        .frame(width: 10, height: 10)

                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 8) {
                            Text(area.nome)
                                .font(.subheadline.bold())
                                .foregroundStyle(DS.textPrimary)

                            // Topic count badge
                            Text("\(topicosReais.count) tópicos")
                                .font(.system(size: 10))
                                .foregroundStyle(DS.textTertiary)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .overlay(
                                    Capsule().stroke(Color(hex: "#3f3f46")!, lineWidth: 1)
                                )
                        }

                        // Meta description
                        if let meta, let desc = meta.descricao, !desc.isEmpty {
                            Text(desc)
                                .font(.caption2)
                                .foregroundStyle(DS.textTertiary)
                                .lineLimit(3)
                        }
                    }

                    Spacer()

                    // Roadmap button
                    if !area.grupos.isEmpty {
                        NavigationLink(destination: RoadmapPlaceholderView(area: area)) {
                            HStack(spacing: 4) {
                                Image(systemName: "map.fill")
                                    .font(.system(size: 10))
                                Text("Roadmap")
                                    .font(.system(size: 10, weight: .medium))
                            }
                            .foregroundStyle(Color(hex: "#818cf8")!)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color(hex: "#6366f1")!.opacity(0.1))
                            .cornerRadius(12)
                        }
                    } else if roadmapGenerating {
                        HStack(spacing: 4) {
                            ProgressView()
                                .scaleEffect(0.6)
                                .tint(DS.textTertiary)
                            Text("Gerando...")
                                .font(.system(size: 10))
                                .foregroundStyle(DS.textTertiary)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(DS.surfaceBg)
                        .cornerRadius(12)
                    }

                    Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                        .font(.caption)
                        .foregroundStyle(DS.textTertiary)
                }
                .padding(16)
            }

            // Expanded content
            if isExpanded {
                Divider().overlay(Color(hex: "#27272a")!)

                VStack(alignment: .leading, spacing: 16) {
                    // Edit link
                    if !isEditing {
                        Button {
                            editNome = area.nome
                            editDescricao = meta?.descricao ?? ""
                            isEditing = true
                        } label: {
                            Text("Editar nome e descrição")
                                .font(.caption)
                                .foregroundStyle(Color(hex: "#818cf8")!)
                        }
                    } else {
                        // Edit form
                        VStack(spacing: 10) {
                            TextField("Nome do assunto", text: $editNome)
                                .textFieldStyle(.plain)
                                .padding(10)
                                .background(Color(hex: "#27272a")!)
                                .cornerRadius(DS.radiusMd)
                                .foregroundStyle(DS.textPrimary)

                            TextField("Descrição / Motivação", text: $editDescricao, axis: .vertical)
                                .textFieldStyle(.plain)
                                .padding(10)
                                .background(Color(hex: "#27272a")!)
                                .cornerRadius(DS.radiusMd)
                                .foregroundStyle(DS.textPrimary)
                                .lineLimit(3...6)

                            HStack(spacing: 8) {
                                Button {
                                    saveEdit()
                                } label: {
                                    HStack(spacing: 4) {
                                        Image(systemName: "checkmark")
                                        Text("Salvar")
                                    }
                                    .font(.caption.bold())
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color(hex: "#4f46e5")!)
                                    .foregroundStyle(.white)
                                    .cornerRadius(DS.radiusMd)
                                }

                                Button {
                                    isEditing = false
                                } label: {
                                    HStack(spacing: 4) {
                                        Image(systemName: "xmark")
                                        Text("Cancelar")
                                    }
                                    .font(.caption)
                                    .foregroundStyle(DS.textTertiary)
                                }
                            }
                        }
                        .padding(12)
                        .background(Color(hex: "#27272a")!.opacity(0.5))
                        .cornerRadius(DS.radiusLg)
                    }

                    // Topics list
                    if topicosReais.isEmpty {
                        Text("Nenhum tópico ainda.")
                            .font(.caption)
                            .foregroundStyle(DS.textMuted)
                    } else {
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(topicosReais) { topico in
                                HStack(spacing: 8) {
                                    Circle()
                                        .fill(Color(hex: "#52525b")!)
                                        .frame(width: 6, height: 6)
                                    Text(topico.nome)
                                        .font(.subheadline)
                                        .foregroundStyle(DS.textPrimary)
                                }
                            }
                        }
                    }

                    // Add topic input
                    HStack(spacing: 8) {
                        TextField("Novo tópico...", text: $newTopicoNome)
                            .textFieldStyle(.plain)
                            .padding(10)
                            .background(Color(hex: "#27272a")!)
                            .cornerRadius(DS.radiusMd)
                            .foregroundStyle(DS.textPrimary)
                            .onSubmit { addTopico() }

                        Button {
                            addTopico()
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                                .foregroundStyle(appState.accent)
                        }
                        .disabled(newTopicoNome.trimmingCharacters(in: .whitespaces).isEmpty)
                    }

                    // Remove subject
                    Button {
                        viewModel.removeArea(area, context: modelContext)
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "trash")
                                .font(.caption2)
                            Text("Remover assunto")
                                .font(.caption)
                        }
                        .foregroundStyle(DS.textMuted)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
        .background(Color(hex: "#18181b")!)
        .overlay(
            RoundedRectangle(cornerRadius: DS.radiusXl)
                .stroke(Color(hex: "#27272a")!, lineWidth: 1)
        )
        .cornerRadius(DS.radiusXl)
    }

    private func addTopico() {
        viewModel.addTopico(to: area, nome: newTopicoNome, context: modelContext)
        newTopicoNome = ""
    }

    private func saveEdit() {
        guard !editNome.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        area.nome = editNome.trimmingCharacters(in: .whitespaces)
        area.atualizadaEm = Date()

        // Update or create meta
        if let meta {
            meta.descricao = editDescricao.trimmingCharacters(in: .whitespaces)
        } else if !editDescricao.trimmingCharacters(in: .whitespaces).isEmpty {
            let newMeta = Topico(
                nome: "Meta: \(editNome)",
                area: area,
                descricao: editDescricao.trimmingCharacters(in: .whitespaces),
                ordem: -1
            )
            modelContext.insert(newMeta)
        }

        try? modelContext.save()
        isEditing = false
        HapticsService.light()
    }
}

// MARK: - Create Form (matches web 3-field form)

struct AssuntoCreateForm: View {
    @ObservedObject var viewModel: LearnViewModel
    @Binding var isVisible: Bool
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext

    @State private var nome = ""
    @State private var porqueAprender = ""
    @State private var topicosTexto = ""
    @State private var isPending = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Field 1: What to learn
            VStack(alignment: .leading, spacing: 6) {
                Text("O que quer aprender?")
                    .font(.caption.bold())
                    .foregroundStyle(DS.textPrimary)

                TextField("Ex: Piano, Machine Learning, Culinária Japonesa, Inglês...", text: $nome)
                    .textFieldStyle(.plain)
                    .padding(12)
                    .background(Color(hex: "#27272a")!)
                    .cornerRadius(DS.radiusLg)
                    .foregroundStyle(DS.textPrimary)
            }

            // Field 2: Why
            VStack(alignment: .leading, spacing: 6) {
                Text("Por que quer aprender isso?")
                    .font(.caption.bold())
                    .foregroundStyle(DS.textPrimary)

                TextField("Qual é sua motivação?", text: $porqueAprender, axis: .vertical)
                    .textFieldStyle(.plain)
                    .padding(12)
                    .background(Color(hex: "#27272a")!)
                    .cornerRadius(DS.radiusLg)
                    .foregroundStyle(DS.textPrimary)
                    .lineLimit(3...5)
                    .frame(minHeight: 80)
            }

            // Field 3: Initial topics
            VStack(alignment: .leading, spacing: 6) {
                Text("Tópicos iniciais (um por linha)")
                    .font(.caption.bold())
                    .foregroundStyle(DS.textPrimary)

                TextEditor(text: $topicosTexto)
                    .scrollContentBackground(.hidden)
                    .font(.system(.caption, design: .monospaced))
                    .padding(12)
                    .background(Color(hex: "#27272a")!)
                    .cornerRadius(DS.radiusLg)
                    .foregroundStyle(DS.textPrimary)
                    .frame(minHeight: 120)
                    .overlay(alignment: .topLeading) {
                        if topicosTexto.isEmpty {
                            Text("Gramática básica\nVocabulário essencial\nConversação\n...")
                                .font(.system(.caption, design: .monospaced))
                                .foregroundStyle(DS.textMuted)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 20)
                                .allowsHitTesting(false)
                        }
                    }
            }

            // Actions
            HStack(spacing: 10) {
                Button {
                    criarAssunto()
                } label: {
                    HStack(spacing: 6) {
                        if isPending {
                            ProgressView().scaleEffect(0.7).tint(.white)
                        }
                        Text("Adicionar assunto")
                            .font(.subheadline.bold())
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        nome.trimmingCharacters(in: .whitespaces).isEmpty
                            ? Color.gray.opacity(0.3)
                            : Color(hex: "#4f46e5")!
                    )
                    .foregroundStyle(.white)
                    .cornerRadius(DS.radiusLg)
                }
                .disabled(nome.trimmingCharacters(in: .whitespaces).isEmpty || isPending)

                if !viewModel.areas.isEmpty {
                    Button {
                        isVisible = false
                    } label: {
                        Text("Cancelar")
                            .font(.subheadline)
                            .foregroundStyle(DS.textTertiary)
                            .padding(.vertical, 12)
                            .padding(.horizontal, 16)
                    }
                }
            }
        }
        .padding(20)
        .background(Color(hex: "#18181b")!)
        .overlay(
            RoundedRectangle(cornerRadius: DS.radiusXl)
                .stroke(Color(hex: "#3f3f46")!, style: StrokeStyle(lineWidth: 2, dash: [8, 4]))
        )
        .cornerRadius(DS.radiusXl)
    }

    private func criarAssunto() {
        isPending = true
        let trimmedNome = nome.trimmingCharacters(in: .whitespaces)
        guard !trimmedNome.isEmpty else { return }

        let usedColors = viewModel.areas.map { $0.cor }
        let cor = AreaColors.next(usedColors: usedColors)
        let codigo = String(trimmedNome.prefix(3)).uppercased()

        let area = Area(codigo: codigo, nome: trimmedNome, cor: cor)
        modelContext.insert(area)

        // Create meta topico if motivation provided
        let trimmedMeta = porqueAprender.trimmingCharacters(in: .whitespaces)
        if !trimmedMeta.isEmpty {
            let meta = Topico(
                nome: "Meta: \(trimmedNome)",
                area: area,
                descricao: trimmedMeta,
                ordem: -1
            )
            modelContext.insert(meta)
        }

        // Create initial topics
        let topicos = topicosTexto
            .split(separator: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        for (idx, nome) in topicos.enumerated() {
            let topico = Topico(nome: nome, area: area, ordem: idx)
            modelContext.insert(topico)
        }

        try? modelContext.save()

        // Reset form
        nome = ""
        porqueAprender = ""
        topicosTexto = ""
        isPending = false
        isVisible = false
        viewModel.loadAreas(context: modelContext)
        HapticsService.success()
    }
}

// MARK: - Add Subject Button (dashed border)

struct AddSubjectButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(Color(hex: "#27272a")!)
                        .frame(width: 48, height: 48)
                    Image(systemName: "plus")
                        .font(.title2)
                        .foregroundStyle(DS.textTertiary)
                }

                Text("Adicionar novo assunto")
                    .font(.caption)
                    .foregroundStyle(DS.textTertiary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 32)
            .overlay(
                RoundedRectangle(cornerRadius: DS.radiusXl)
                    .stroke(Color(hex: "#3f3f46")!, style: StrokeStyle(lineWidth: 2, dash: [8, 4]))
            )
        }
    }
}

// MARK: - Roadmap placeholder (full roadmap would use a graph library)

struct RoadmapPlaceholderView: View {
    let area: Area

    var body: some View {
        ZStack {
            DS.bg.ignoresSafeArea()

            VStack(spacing: 20) {
                Image(systemName: "map.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(Color(hex: "#818cf8")!)

                Text("Roadmap: \(area.nome)")
                    .font(.title2.bold())
                    .foregroundStyle(DS.textPrimary)

                if area.grupos.isEmpty {
                    Text("Nenhum roadmap gerado ainda.")
                        .foregroundStyle(DS.textSecondary)
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            ForEach(area.grupos.sorted { $0.ordem < $1.ordem }) { grupo in
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(grupo.nome)
                                        .font(.headline)
                                        .foregroundStyle(Color(hex: grupo.cor) ?? .white)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 8)
                                        .background((Color(hex: grupo.cor) ?? .white).opacity(0.15))
                                        .cornerRadius(DS.radiusLg)

                                    ForEach(grupo.topicos.sorted { $0.ordem < $1.ordem }) { topico in
                                        HStack(spacing: 8) {
                                            Image(systemName: topico.status.icon)
                                                .font(.caption)
                                                .foregroundStyle(statusColor(topico.status))
                                            Text(topico.nome)
                                                .font(.subheadline)
                                                .foregroundStyle(DS.textPrimary)
                                        }
                                        .padding(.leading, 24)
                                    }
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private func statusColor(_ status: StatusTopico) -> Color {
        switch status {
        case .naoIniciado: return .gray
        case .emAndamento: return Color(hex: "#6366f1")!
        case .revisando: return Color(hex: "#eab308")!
        case .dominado: return Color(hex: "#6366f1")!
        }
    }
}

#Preview {
    LearnView()
        .environmentObject(AppState())
        .modelContainer(for: [Area.self, Topico.self, RoadmapGrupo.self])
}
