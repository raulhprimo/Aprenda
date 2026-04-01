import SwiftUI
import SwiftData

struct SessionStartView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = SessionViewModel()

    @Query(filter: #Predicate<Area> { $0.ativa == true }, sort: \Area.nome)
    private var areas: [Area]

    @State private var showNotes = false
    @State private var showFlashcardCreator = false
    @State private var savedSession: Sessao?

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                switch viewModel.timerState {
                case .idle:
                    sessionSetup
                case .focus, .breakTime:
                    timerView
                case .done:
                    sessionDone
                }
            }
            .navigationTitle("Estudar")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    // MARK: - Setup

    private var sessionSetup: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Area picker
                VStack(alignment: .leading, spacing: 12) {
                    Text("Assunto")
                        .font(.headline)
                        .foregroundStyle(.white)

                    if areas.isEmpty {
                        Text("Adicione um assunto na aba Aprender primeiro.")
                            .foregroundStyle(.gray)
                            .padding()
                    } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(areas) { area in
                                    Button {
                                        viewModel.selectedArea = area
                                        viewModel.selectedTopico = nil
                                        HapticsService.selection()
                                    } label: {
                                        HStack(spacing: 6) {
                                            Image(systemName: area.icone)
                                            Text(area.nome)
                                        }
                                        .font(.subheadline)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 10)
                                        .background(
                                            viewModel.selectedArea?.id == area.id
                                                ? area.corUI.opacity(0.2)
                                                : Color.white.opacity(0.05)
                                        )
                                        .foregroundStyle(
                                            viewModel.selectedArea?.id == area.id
                                                ? area.corUI
                                                : .white
                                        )
                                        .cornerRadius(10)
                                    }
                                }
                            }
                        }
                    }
                }

                // Topic picker
                if let area = viewModel.selectedArea, !area.topicosAtivos.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Tópico")
                            .font(.headline)
                            .foregroundStyle(.white)

                        ForEach(area.topicosAtivos) { topico in
                            Button {
                                viewModel.selectedTopico = topico
                                HapticsService.selection()
                            } label: {
                                HStack {
                                    Image(systemName: topico.status.icon)
                                        .foregroundStyle(statusColor(topico.status))
                                    Text(topico.nome)
                                        .foregroundStyle(.white)
                                    Spacer()
                                    if viewModel.selectedTopico?.id == topico.id {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(Color(hex: "#84cc16")!)
                                    }
                                }
                                .padding(12)
                                .background(
                                    viewModel.selectedTopico?.id == topico.id
                                        ? Color(hex: "#84cc16")!.opacity(0.1)
                                        : Color.white.opacity(0.05)
                                )
                                .cornerRadius(10)
                            }
                        }
                    }
                }

                // Focus duration
                VStack(alignment: .leading, spacing: 12) {
                    Text("Duração do foco")
                        .font(.headline)
                        .foregroundStyle(.white)

                    HStack(spacing: 8) {
                        ForEach(viewModel.focusOptions, id: \.self) { mins in
                            Button {
                                viewModel.focusDuration = mins
                                viewModel.timeRemaining = mins * 60
                                HapticsService.selection()
                            } label: {
                                Text("\(mins)min")
                                    .font(.subheadline.bold())
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(
                                        viewModel.focusDuration == mins
                                            ? Color(hex: "#84cc16")!.opacity(0.2)
                                            : Color.white.opacity(0.05)
                                    )
                                    .foregroundStyle(
                                        viewModel.focusDuration == mins
                                            ? Color(hex: "#84cc16")!
                                            : .white
                                    )
                                    .cornerRadius(10)
                            }
                        }
                    }
                }

                // Start button
                Button {
                    viewModel.startFocus()
                } label: {
                    HStack {
                        Image(systemName: "play.fill")
                        Text("Iniciar Sessão")
                    }
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        viewModel.selectedArea != nil
                            ? Color(hex: "#84cc16")!
                            : Color.gray
                    )
                    .foregroundStyle(.black)
                    .cornerRadius(14)
                }
                .disabled(viewModel.selectedArea == nil)
            }
            .padding()
        }
    }

    // MARK: - Timer

    private var timerView: some View {
        VStack(spacing: 40) {
            Spacer()

            // Timer label
            Text(viewModel.timerState == .breakTime ? "Pausa" : "Foco")
                .font(.title3)
                .foregroundStyle(.gray)

            // Timer circle
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.08), lineWidth: 8)
                    .frame(width: 250, height: 250)

                Circle()
                    .trim(from: 0, to: viewModel.progress)
                    .stroke(
                        Color(hex: "#84cc16")!,
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .frame(width: 250, height: 250)
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1), value: viewModel.progress)

                Text(viewModel.timeString)
                    .font(.system(size: 56, weight: .light, design: .monospaced))
                    .foregroundStyle(.white)
            }

            // Pomodoro count
            HStack(spacing: 4) {
                ForEach(0..<max(viewModel.pomodorosCompleted, 1), id: \.self) { i in
                    Image(systemName: i < viewModel.pomodorosCompleted ? "circle.fill" : "circle")
                        .font(.caption)
                        .foregroundStyle(Color(hex: "#84cc16")!)
                }
            }

            Spacer()

            // Controls
            HStack(spacing: 20) {
                Button {
                    viewModel.reset()
                } label: {
                    Image(systemName: "xmark")
                        .font(.title2)
                        .frame(width: 56, height: 56)
                        .background(Color.white.opacity(0.08))
                        .foregroundStyle(.white)
                        .clipShape(Circle())
                }

                Button {
                    showNotes.toggle()
                } label: {
                    Image(systemName: "note.text")
                        .font(.title2)
                        .frame(width: 56, height: 56)
                        .background(Color.white.opacity(0.08))
                        .foregroundStyle(.white)
                        .clipShape(Circle())
                }
            }
            .padding(.bottom, 40)
        }
        .sheet(isPresented: $showNotes) {
            NotesSheet(notes: $viewModel.notes)
        }
    }

    // MARK: - Done

    private var sessionDone: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(Color(hex: "#84cc16")!)

            Text("Sessão concluída!")
                .font(.title.bold())
                .foregroundStyle(.white)

            VStack(spacing: 8) {
                Text("\(viewModel.totalFocusTime / 60) minutos de foco")
                Text("\(viewModel.pomodorosCompleted) pomodoro\(viewModel.pomodorosCompleted == 1 ? "" : "s")")
            }
            .foregroundStyle(.gray)

            // Notes button
            Button {
                showNotes.toggle()
            } label: {
                HStack {
                    Image(systemName: "note.text")
                    Text(viewModel.notes.isEmpty ? "Adicionar notas" : "Editar notas")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.white.opacity(0.08))
                .foregroundStyle(.white)
                .cornerRadius(12)
            }

            Spacer()

            // Actions
            VStack(spacing: 12) {
                Button {
                    savedSession = viewModel.saveSession(context: modelContext)
                    showFlashcardCreator = true
                } label: {
                    HStack {
                        Image(systemName: "rectangle.stack.badge.plus")
                        Text("Salvar e criar flashcards")
                    }
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(hex: "#84cc16")!)
                    .foregroundStyle(.black)
                    .cornerRadius(14)
                }

                Button {
                    _ = viewModel.saveSession(context: modelContext)
                    viewModel.reset()
                } label: {
                    Text("Salvar sem flashcards")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white.opacity(0.08))
                        .foregroundStyle(.white)
                        .cornerRadius(14)
                }

                Button {
                    viewModel.startFocus()
                } label: {
                    Text("Mais um pomodoro")
                        .foregroundStyle(.gray)
                }
            }
            .padding(.bottom, 20)
        }
        .padding()
        .sheet(isPresented: $showNotes) {
            NotesSheet(notes: $viewModel.notes)
        }
        .sheet(isPresented: $showFlashcardCreator) {
            if let sessao = savedSession {
                FlashcardCreatorSheet(sessao: sessao) {
                    viewModel.reset()
                }
            }
        }
    }

    private func statusColor(_ status: StatusTopico) -> Color {
        switch status {
        case .naoIniciado: return .gray
        case .emAndamento: return .blue
        case .revisando: return .orange
        case .dominado: return .green
        }
    }
}

// MARK: - Notes Sheet

struct NotesSheet: View {
    @Binding var notes: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                TextEditor(text: $notes)
                    .scrollContentBackground(.hidden)
                    .padding()
                    .foregroundStyle(.white)
            }
            .navigationTitle("Notas")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Pronto") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

#Preview {
    SessionStartView()
        .modelContainer(for: [Area.self, Topico.self, Sessao.self])
}
