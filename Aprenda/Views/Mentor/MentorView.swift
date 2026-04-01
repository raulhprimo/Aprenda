import SwiftUI
import SwiftData

struct MentorView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = MentorViewModel()

    var body: some View {
        Group {
            if let conversa = viewModel.currentConversation {
                ChatView(conversa: conversa, viewModel: viewModel)
            } else {
                conversationList
            }
        }
        .navigationTitle("Mentor")
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear {
            viewModel.loadConversations(context: modelContext)
        }
    }

    private var conversationList: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack {
                if viewModel.conversations.isEmpty {
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "bubble.left.and.bubble.right.fill")
                            .font(.system(size: 48))
                            .foregroundStyle(Color(hex: "#84cc16")!)

                        Text("Seu mentor de estudos")
                            .font(.title2.bold())
                            .foregroundStyle(.white)

                        Text("Tire dúvidas, peça explicações,\ne receba sugestões personalizadas.")
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.gray)
                    }
                    Spacer()
                } else {
                    List {
                        ForEach(viewModel.conversations) { conversa in
                            Button {
                                viewModel.currentConversation = conversa
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(conversa.titulo)
                                        .foregroundStyle(.white)
                                    Text(conversa.atualizadaEm.timeAgoShort())
                                        .font(.caption)
                                        .foregroundStyle(.gray)
                                }
                            }
                            .listRowBackground(Color.white.opacity(0.05))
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

                Button {
                    viewModel.createConversation(context: modelContext)
                } label: {
                    HStack {
                        Image(systemName: "plus")
                        Text("Nova conversa")
                    }
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(hex: "#84cc16")!)
                    .foregroundStyle(.black)
                    .cornerRadius(14)
                }
                .padding()
            }
        }
    }
}

struct ChatView: View {
    @Bindable var conversa: ConversaMentor
    @ObservedObject var viewModel: MentorViewModel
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
                            HStack {
                                ProgressView()
                                    .tint(.gray)
                                Text("Pensando...")
                                    .font(.caption)
                                    .foregroundStyle(.gray)
                                Spacer()
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding()
                }
                .onChange(of: conversa.mensagens.count) {
                    if let lastId = conversa.mensagens.last?.id {
                        withAnimation {
                            proxy.scrollTo(lastId, anchor: .bottom)
                        }
                    }
                }
            }

            // Input
            HStack(spacing: 12) {
                TextField("Pergunte algo...", text: $viewModel.inputText, axis: .vertical)
                    .textFieldStyle(.plain)
                    .padding(12)
                    .background(Color.white.opacity(0.08))
                    .cornerRadius(12)
                    .foregroundStyle(.white)
                    .lineLimit(1...4)

                Button {
                    viewModel.sendMessage(context: modelContext)
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.title)
                        .foregroundStyle(
                            viewModel.inputText.isEmpty
                                ? Color.gray
                                : Color(hex: "#84cc16")!
                        )
                }
                .disabled(viewModel.inputText.isEmpty || viewModel.isLoading)
            }
            .padding()
            .background(Color.black)
        }
        .background(Color.black)
        .navigationBarBackButtonHidden(false)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(conversa.titulo)
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
                    .lineLimit(1)
            }
        }
    }
}

struct MessageBubble: View {
    let message: MensagemChat

    var isUser: Bool { message.role == "user" }

    var body: some View {
        HStack {
            if isUser { Spacer(minLength: 60) }

            Text(message.content)
                .font(.subheadline)
                .padding(12)
                .background(isUser ? Color(hex: "#84cc16")!.opacity(0.15) : Color.white.opacity(0.08))
                .foregroundStyle(.white)
                .cornerRadius(16, corners: isUser ? [.topLeading, .topTrailing, .bottomLeading] : [.topLeading, .topTrailing, .bottomTrailing])

            if !isUser { Spacer(minLength: 60) }
        }
    }
}

// Rounded specific corners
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
    NavigationStack {
        MentorView()
    }
    .modelContainer(for: [ConversaMentor.self])
}
