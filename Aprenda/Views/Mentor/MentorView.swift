import SwiftUI
import SwiftData

struct MentorView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = MentorViewModel()
    @State private var showConversations = false

    var body: some View {
        NavigationStack {
            ZStack {
                DS.bg.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Top bar with conversations
                    mentorTopBar

                    // Chat area
                    if let conversa = viewModel.currentConversation {
                        ChatView(conversa: conversa, viewModel: viewModel)
                    } else {
                        emptyMentorState
                    }
                }
            }
            .navigationTitle("Mentor IA")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        viewModel.createConversation(context: modelContext)
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(appState.accent)
                    }
                }
            }
            .sheet(isPresented: $showConversations) {
                ConversationListSheet(viewModel: viewModel)
            }
        }
        .onAppear {
            viewModel.loadConversations(context: modelContext)
        }
    }

    // MARK: - Top bar

    private var mentorTopBar: some View {
        VStack(spacing: 0) {
            if !viewModel.conversations.isEmpty {
                Button {
                    showConversations = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "bubble.left.and.bubble.right")
                            .font(.caption)
                        Text("Conversas (\(viewModel.conversations.count))")
                            .font(.caption.bold())
                        Image(systemName: "chevron.down")
                            .font(.caption2)
                    }
                    .foregroundStyle(DS.textSecondary)
                    .padding(.vertical, 10)
                }
            }

            Divider().overlay(DS.border)
        }
    }

    // MARK: - Empty state

    private var emptyMentorState: some View {
        ScrollView {
            VStack(spacing: 28) {
                Spacer().frame(height: 40)

                // Brain icon
                ZStack {
                    Circle()
                        .fill(Color(hex: "#a855f7")!.opacity(0.1))
                        .frame(width: 80, height: 80)
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 36))
                        .foregroundStyle(Color(hex: "#a855f7")!)
                }

                // Welcome
                VStack(spacing: 8) {
                    Text("Oi! 👋")
                        .font(.title2.bold())
                        .foregroundStyle(DS.textPrimary)

                    Text("Eu sou seu mentor pessoal. Conheço seu perfil e posso agir na plataforma por você — adicionar assuntos, organizar tópicos e mais. Basta conversar!")
                        .font(.subheadline)
                        .foregroundStyle(DS.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }

                // Quick prompts
                VStack(spacing: 8) {
                    HStack(spacing: 8) {
                        PromptSuggestionButton(text: "Quero aprender inglês para o PROFIC") {
                            startWithPrompt("Quero aprender inglês para o PROFIC")
                        }
                        PromptSuggestionButton(text: "Monte um plano de estudo") {
                            startWithPrompt("Monte um plano de estudo")
                        }
                    }
                    HStack(spacing: 8) {
                        PromptSuggestionButton(text: "Como manter a consistência?") {
                            startWithPrompt("Como manter a consistência?")
                        }
                        PromptSuggestionButton(text: "Analise meu perfil") {
                            startWithPrompt("Analise meu perfil")
                        }
                    }
                }
                .padding(.horizontal, 16)

                // Techniques section
                TecnicasSection(onActivate: { tecnica in
                    viewModel.tecnicaAtiva = tecnica
                    viewModel.createConversation(context: modelContext)
                })

                Spacer()
            }
        }
    }

    private func startWithPrompt(_ text: String) {
        viewModel.createConversation(context: modelContext)
        viewModel.inputText = text
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            viewModel.sendMessage(context: modelContext)
        }
    }
}

// MARK: - Prompt Suggestion Button

struct PromptSuggestionButton: View {
    let text: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.caption)
                .foregroundStyle(DS.textSecondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .overlay(
                    Capsule()
                        .stroke(Color(hex: "#3f3f46")!, lineWidth: 1)
                )
                .clipShape(Capsule())
        }
    }
}

// MARK: - Tecnicas Section

struct TecnicasSection: View {
    let onActivate: (TecnicaEstudo) -> Void
    @State private var expanded = false
    @State private var selectedTecnica: TecnicaEstudo?

    var body: some View {
        VStack(spacing: 12) {
            Button {
                withAnimation(.spring(response: 0.3)) { expanded.toggle() }
            } label: {
                HStack(spacing: 8) {
                    Text("🧰")
                    Text("Técnicas de Estudo")
                        .font(.subheadline.bold())
                        .foregroundStyle(DS.textPrimary)
                    Spacer()
                    Image(systemName: expanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundStyle(DS.textSecondary)
                }
                .padding(.horizontal, 16)
            }

            if expanded {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(TecnicaEstudo.todas) { tecnica in
                        TecnicaCard(tecnica: tecnica, isSelected: selectedTecnica?.id == tecnica.id) {
                            withAnimation {
                                if selectedTecnica?.id == tecnica.id {
                                    selectedTecnica = nil
                                } else {
                                    selectedTecnica = tecnica
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)

                // Detail view
                if let tecnica = selectedTecnica {
                    TecnicaDetailCard(tecnica: tecnica) {
                        onActivate(tecnica)
                    }
                    .padding(.horizontal, 16)
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
        }
    }
}

struct TecnicaCard: View {
    let tecnica: TecnicaEstudo
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Text(tecnica.emoji)
                        .font(.title3)
                    Text(tecnica.nome)
                        .font(.caption.bold())
                        .foregroundStyle(tecnica.cor)
                }

                Text(tecnica.tag)
                    .font(.system(size: 10))
                    .foregroundStyle(DS.textTertiary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(isSelected ? tecnica.corBg : DS.surfaceBg)
            .overlay(
                RoundedRectangle(cornerRadius: DS.radiusLg)
                    .stroke(isSelected ? tecnica.cor.opacity(0.3) : DS.border, lineWidth: 1)
            )
            .cornerRadius(DS.radiusLg)
        }
    }
}

struct TecnicaDetailCard: View {
    let tecnica: TecnicaEstudo
    let onActivate: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text(tecnica.emoji).font(.title2)
                VStack(alignment: .leading, spacing: 2) {
                    Text(tecnica.nome)
                        .font(.subheadline.bold())
                        .foregroundStyle(tecnica.cor)
                    Text(tecnica.tag)
                        .font(.caption2)
                        .foregroundStyle(DS.textTertiary)
                }
            }

            Text(tecnica.descricao)
                .font(.caption)
                .foregroundStyle(DS.textSecondary)

            VStack(alignment: .leading, spacing: 6) {
                Text("Como funciona:")
                    .font(.caption.bold())
                    .foregroundStyle(DS.textPrimary)

                ForEach(Array(tecnica.passos.enumerated()), id: \.offset) { idx, passo in
                    HStack(alignment: .top, spacing: 8) {
                        Text("\(idx + 1).")
                            .font(.caption2.bold())
                            .foregroundStyle(tecnica.cor)
                            .frame(width: 16)
                        Text(passo)
                            .font(.caption)
                            .foregroundStyle(DS.textSecondary)
                    }
                }
            }

            Button(action: onActivate) {
                HStack(spacing: 6) {
                    Image(systemName: "play.fill")
                        .font(.caption)
                    Text("Ativar")
                        .font(.caption.bold())
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(tecnica.cor)
                .foregroundStyle(.black)
                .cornerRadius(DS.radiusLg)
            }
        }
        .padding(16)
        .background(tecnica.corBg)
        .overlay(
            RoundedRectangle(cornerRadius: DS.radiusXl)
                .stroke(tecnica.cor.opacity(0.3), lineWidth: 1)
        )
        .cornerRadius(DS.radiusXl)
    }
}

// MARK: - Chat View

struct ChatView: View {
    @Bindable var conversa: ConversaMentor
    @ObservedObject var viewModel: MentorViewModel
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        VStack(spacing: 0) {
            // Messages
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(conversa.mensagens) { msg in
                            MessageBubble(message: msg)
                                .id(msg.id)
                        }

                        if viewModel.isLoading {
                            LoadingDots()
                                .id("loading")
                        }
                    }
                    .padding()
                }
                .onChange(of: conversa.mensagens.count) {
                    scrollToBottom(proxy)
                }
                .onChange(of: viewModel.isLoading) {
                    if viewModel.isLoading {
                        withAnimation { proxy.scrollTo("loading", anchor: .bottom) }
                    }
                }
            }

            Divider().overlay(DS.border)

            // Active technique badge
            if let tecnica = viewModel.tecnicaAtiva {
                HStack(spacing: 8) {
                    Text(tecnica.emoji)
                    Text("\(tecnica.nome) ativo")
                        .font(.caption)
                        .foregroundStyle(tecnica.cor)
                    Text("— converse normalmente, a técnica guia por trás")
                        .font(.caption2)
                        .foregroundStyle(DS.textTertiary)
                    Spacer()
                    Button {
                        viewModel.tecnicaAtiva = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.caption)
                            .foregroundStyle(DS.textTertiary)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(tecnica.corBg)
            }

            // Input
            HStack(spacing: 10) {
                TextField(
                    viewModel.tecnicaAtiva != nil
                        ? "\(viewModel.tecnicaAtiva!.nome): escreva sobre o que quer praticar..."
                        : "Pergunte algo ao seu mentor...",
                    text: $viewModel.inputText,
                    axis: .vertical
                )
                .textFieldStyle(.plain)
                .padding(12)
                .background(DS.inputBg)
                .cornerRadius(DS.radiusXl)
                .foregroundStyle(DS.textPrimary)
                .lineLimit(1...4)

                Button {
                    viewModel.sendMessage(context: modelContext)
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.title)
                        .foregroundStyle(
                            viewModel.inputText.trimmingCharacters(in: .whitespaces).isEmpty
                                ? Color.gray
                                : Color(hex: "#6366f1")!
                        )
                }
                .disabled(viewModel.inputText.trimmingCharacters(in: .whitespaces).isEmpty || viewModel.isLoading)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            // Footer
            Text("Multi-agente — Pesquisador + Pedagogo + Avaliador + Coach")
                .font(.system(size: 10))
                .foregroundStyle(DS.textMuted)
                .padding(.bottom, 8)
        }
    }

    private func scrollToBottom(_ proxy: ScrollViewProxy) {
        if let lastId = conversa.mensagens.last?.id {
            withAnimation { proxy.scrollTo(lastId, anchor: .bottom) }
        }
    }
}

// MARK: - Message Bubble

struct MessageBubble: View {
    let message: MensagemChat
    var isUser: Bool { message.role == "user" }

    var body: some View {
        HStack {
            if isUser { Spacer(minLength: 60) }

            Text(message.content)
                .font(.subheadline)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(isUser ? Color(hex: "#4f46e5")! : Color(hex: "#27272a")!)
                .foregroundStyle(.white)
                .cornerRadius(16, corners: isUser
                    ? [.topLeading, .topTrailing, .bottomLeading]
                    : [.topLeading, .topTrailing, .bottomTrailing]
                )

            if !isUser { Spacer(minLength: 60) }
        }
    }
}

// MARK: - Loading Dots

struct LoadingDots: View {
    @State private var dotOpacities: [Double] = [0.3, 0.3, 0.3]

    var body: some View {
        HStack(spacing: 16) {
            HStack(spacing: 6) {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(DS.textTertiary)
                        .frame(width: 8, height: 8)
                        .opacity(dotOpacities[i])
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color(hex: "#27272a")!)
            .cornerRadius(16, corners: [.topLeading, .topTrailing, .bottomTrailing])

            Spacer()
        }
        .onAppear { animateDots() }
    }

    private func animateDots() {
        for i in 0..<3 {
            withAnimation(.easeInOut(duration: 0.5).repeatForever().delay(Double(i) * 0.15)) {
                dotOpacities[i] = 1.0
            }
        }
    }
}

// MARK: - Conversation List Sheet

struct ConversationListSheet: View {
    @ObservedObject var viewModel: MentorViewModel
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                DS.bg.ignoresSafeArea()

                List {
                    ForEach(viewModel.conversations) { conversa in
                        Button {
                            viewModel.currentConversation = conversa
                            dismiss()
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "bubble.left.and.bubble.right")
                                    .font(.caption)
                                    .foregroundStyle(DS.textTertiary)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(conversa.titulo)
                                        .font(.subheadline)
                                        .foregroundStyle(DS.textPrimary)
                                        .lineLimit(1)

                                    Text(conversa.atualizadaEm.timeAgoShort())
                                        .font(.caption2)
                                        .foregroundStyle(DS.textTertiary)
                                }
                            }
                        }
                        .listRowBackground(
                            viewModel.currentConversation?.id == conversa.id
                                ? Color(hex: "#27272a")!
                                : Color.clear
                        )
                        .swipeActions {
                            Button(role: .destructive) {
                                viewModel.deleteConversation(conversa, context: modelContext)
                            } label: {
                                Label("Excluir", systemImage: "trash")
                            }
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Conversas")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fechar") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        viewModel.createConversation(context: modelContext)
                        dismiss()
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

// MARK: - Rounded Corners Helper

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat
    var corners: UIRectCorner

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

#Preview {
    MentorView()
        .environmentObject(AppState())
        .modelContainer(for: [ConversaMentor.self])
}
