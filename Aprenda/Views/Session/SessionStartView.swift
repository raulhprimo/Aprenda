import SwiftUI
import SwiftData

struct SessionStartView: View {
    @EnvironmentObject var appState: AppState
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
                DS.bg.ignoresSafeArea()

                switch viewModel.timerState {
                case .idle:
                    sessionSetup
                case .focus, .breakTime:
                    timerView
                case .done:
                    sessionDone
                }
            }
            .navigationTitle("Sessão")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    // MARK: - Setup

    private var sessionSetup: some View {
        ScrollView {
            VStack(spacing: 24) {
                PageHeader(
                    icon: "timer",
                    iconColor: appState.accent,
                    title: "Sessão de Estudo",
                    subtitle: "Escolha o assunto, configure o timer e comece a focar."
                )

                // Area picker
                VStack(alignment: .leading, spacing: 10) {
                    Text("Assunto")
                        .font(.subheadline.bold())
                        .foregroundStyle(DS.textPrimary)

                    if areas.isEmpty {
                        Text("Adicione um assunto na aba Aprender primeiro.")
                            .font(.caption)
                            .foregroundStyle(DS.textTertiary)
                            .padding()
                    } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(areas) { area in
                                    Button {
                                        viewModel.selectedArea = area
                                        viewModel.selectedTopico = nil
                                        HapticsService.selection()
                                    } label: {
                                        HStack(spacing: 6) {
                                            Circle()
                                                .fill(area.corUI)
                                                .frame(width: 8, height: 8)
                                            Text(area.nome)
                                        }
                                        .font(.caption)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(
                                            viewModel.selectedArea?.id == area.id
                                                ? area.corUI.opacity(0.15)
                                                : DS.surfaceBg
                                        )
                                        .foregroundStyle(
                                            viewModel.selectedArea?.id == area.id
                                                ? area.corUI : DS.textPrimary
                                        )
                                        .overlay(
                                            Capsule().stroke(
                                                viewModel.selectedArea?.id == area.id
                                                    ? area.corUI.opacity(0.3) : DS.border,
                                                lineWidth: 1
                                            )
                                        )
                                        .clipShape(Capsule())
                                    }
                                }
                            }
                        }
                    }
                }

                // Topic picker
                if let area = viewModel.selectedArea {
                    let topicosReais = area.topicos.filter { $0.ordem >= 0 }.sorted { $0.ordem < $1.ordem }
                    if !topicosReais.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Tópico")
                                .font(.subheadline.bold())
                                .foregroundStyle(DS.textPrimary)

                            ForEach(topicosReais) { topico in
                                Button {
                                    viewModel.selectedTopico = topico
                                    HapticsService.selection()
                                } label: {
                                    HStack(spacing: 10) {
                                        Image(systemName: topico.status.icon)
                                            .font(.caption)
                                            .foregroundStyle(statusColor(topico.status))
                                        Text(topico.nome)
                                            .font(.subheadline)
                                            .foregroundStyle(DS.textPrimary)
                                        Spacer()
                                        if viewModel.selectedTopico?.id == topico.id {
                                            Image(systemName: "checkmark")
                                                .font(.caption)
                                                .foregroundStyle(appState.accent)
                                        }
                                    }
                                    .padding(12)
                                    .background(
                                        viewModel.selectedTopico?.id == topico.id
                                            ? appState.accentDimmed : DS.surfaceBg
                                    )
                                    .cornerRadius(DS.radiusLg)
                                }
                            }
                        }
                    }
                }

                // Duration picker
                VStack(alignment: .leading, spacing: 10) {
                    Text("Duração do foco")
                        .font(.subheadline.bold())
                        .foregroundStyle(DS.textPrimary)

                    HStack(spacing: 6) {
                        ForEach(viewModel.focusOptions, id: \.self) { mins in
                            Button {
                                viewModel.focusDuration = mins
                                viewModel.timeRemaining = mins * 60
                                HapticsService.selection()
                            } label: {
                                Text("\(mins)m")
                                    .font(.caption.bold())
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(
                                        viewModel.focusDuration == mins
                                            ? appState.accentDimmed : DS.surfaceBg
                                    )
                                    .foregroundStyle(
                                        viewModel.focusDuration == mins
                                            ? appState.accent : DS.textPrimary
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: DS.radiusLg)
                                            .stroke(
                                                viewModel.focusDuration == mins
                                                    ? appState.accent.opacity(0.3) : DS.border,
                                                lineWidth: 1
                                            )
                                    )
                                    .cornerRadius(DS.radiusLg)
                            }
                        }
                    }
                }

                // Start button
                Button {
                    viewModel.startFocus()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "play.fill")
                        Text("Iniciar Sessão")
                    }
                    .font(.subheadline.bold())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        viewModel.selectedArea != nil
                            ? Color(hex: "#4f46e5")! : Color.gray.opacity(0.3)
                    )
                    .foregroundStyle(.white)
                    .cornerRadius(DS.radiusLg)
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

            Text(viewModel.timerState == .breakTime ? "☕ Pausa" : "Focando")
                .font(.subheadline)
                .foregroundStyle(DS.textTertiary)

            ZStack {
                Circle()
                    .stroke(DS.border, lineWidth: 8)
                    .frame(width: 250, height: 250)

                Circle()
                    .trim(from: 0, to: viewModel.progress)
                    .stroke(
                        viewModel.timerState == .breakTime
                            ? Color.cyan
                            : appState.accent,
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .frame(width: 250, height: 250)
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1), value: viewModel.progress)

                VStack(spacing: 4) {
                    Text(viewModel.timeString)
                        .font(.system(size: 52, weight: .light, design: .monospaced))
                        .foregroundStyle(DS.textPrimary)

                    Text(viewModel.timerState == .breakTime ? "PAUSA" : "FOCO")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(4)
                        .foregroundStyle(DS.textTertiary)
                }
            }

            // Pomodoro dots
            HStack(spacing: 6) {
                ForEach(0..<max(viewModel.pomodorosCompleted + 1, 1), id: \.self) { i in
                    Circle()
                        .fill(i < viewModel.pomodorosCompleted ? appState.accent : DS.border)
                        .frame(width: 8, height: 8)
                }
            }

            Spacer()

            HStack(spacing: 20) {
                Button {
                    viewModel.reset()
                } label: {
                    Image(systemName: "xmark")
                        .font(.title3)
                        .frame(width: 52, height: 52)
                        .background(DS.surfaceBg)
                        .foregroundStyle(DS.textPrimary)
                        .clipShape(Circle())
                }

                Button {
                    showNotes.toggle()
                } label: {
                    Image(systemName: "note.text")
                        .font(.title3)
                        .frame(width: 52, height: 52)
                        .background(DS.surfaceBg)
                        .foregroundStyle(DS.textPrimary)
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
                .font(.system(size: 60))
                .foregroundStyle(appState.accent)

            Text("Sessão concluída!")
                .font(.title2.bold())
                .foregroundStyle(DS.textPrimary)

            VStack(spacing: 6) {
                Text("\(viewModel.totalFocusTime / 60) minutos de foco")
                Text("\(viewModel.pomodorosCompleted) pomodoro\(viewModel.pomodorosCompleted == 1 ? "" : "s")")
            }
            .font(.subheadline)
            .foregroundStyle(DS.textSecondary)

            Button {
                showNotes.toggle()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "note.text")
                    Text(viewModel.notes.isEmpty ? "Adicionar notas" : "Editar notas")
                }
                .font(.subheadline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(DS.surfaceBg)
                .foregroundStyle(DS.textPrimary)
                .overlay(RoundedRectangle(cornerRadius: DS.radiusLg).stroke(DS.border))
                .cornerRadius(DS.radiusLg)
            }
            .padding(.horizontal)

            Spacer()

            VStack(spacing: 12) {
                Button {
                    savedSession = viewModel.saveSession(context: modelContext)
                    showFlashcardCreator = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "rectangle.stack.badge.plus")
                        Text("Salvar e criar flashcards")
                    }
                    .font(.subheadline.bold())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color(hex: "#4f46e5")!)
                    .foregroundStyle(.white)
                    .cornerRadius(DS.radiusLg)
                }

                Button {
                    _ = viewModel.saveSession(context: modelContext)
                    viewModel.reset()
                } label: {
                    Text("Salvar sem flashcards")
                        .font(.subheadline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(DS.surfaceBg)
                        .foregroundStyle(DS.textPrimary)
                        .cornerRadius(DS.radiusLg)
                }

                Button {
                    viewModel.startFocus()
                } label: {
                    Text("Mais um pomodoro")
                        .font(.caption)
                        .foregroundStyle(DS.textTertiary)
                }
            }
            .padding()
        }
        .sheet(isPresented: $showNotes) {
            NotesSheet(notes: $viewModel.notes)
        }
        .sheet(isPresented: $showFlashcardCreator) {
            if let sessao = savedSession {
                FlashcardCreatorSheet(sessao: sessao) { viewModel.reset() }
            }
        }
    }

    private func statusColor(_ status: StatusTopico) -> Color {
        switch status {
        case .naoIniciado: return .gray
        case .emAndamento: return Color(hex: "#6366f1")!
        case .revisando: return Color(hex: "#eab308")!
        case .dominado: return Color(hex: "#22c55e")!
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
                DS.bg.ignoresSafeArea()
                TextEditor(text: $notes)
                    .scrollContentBackground(.hidden)
                    .padding()
                    .foregroundStyle(DS.textPrimary)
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
        .environmentObject(AppState())
        .modelContainer(for: [Area.self, Topico.self, Sessao.self])
}
