import SwiftUI
import SwiftData

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @State private var currentStep = 0
    @State private var nome = ""
    @State private var ocupacao = ""
    @State private var formacao = ""
    @State private var estiloAprendizagem = ""
    @State private var dificuldades: [String] = []
    @State private var horasDisponiveis = "2"
    @State private var horarioPreferido = "manha"
    @State private var porQueAprender = ""
    @State private var principalQueixa = ""
    @State private var objetivoCurto = ""

    private let totalSteps = 5

    var body: some View {
        ZStack {
            DS.bg.ignoresSafeArea()

            VStack(spacing: 0) {
                // Progress bar
                HStack(spacing: 4) {
                    ForEach(0..<totalSteps, id: \.self) { step in
                        Capsule()
                            .fill(step <= currentStep ? appState.accent : DS.border)
                            .frame(height: 3)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)

                Text("Passo \(currentStep + 1) de \(totalSteps)")
                    .font(.system(size: 10))
                    .foregroundStyle(DS.textTertiary)
                    .padding(.top, 8)

                ScrollView {
                    VStack(spacing: 24) {
                        switch currentStep {
                        case 0: stepIdentidade
                        case 1: stepCognitivo
                        case 2: stepDesafios
                        case 3: stepRotina
                        case 4: stepMotivacao
                        default: EmptyView()
                        }
                    }
                    .padding(24)
                }

                // Navigation
                HStack(spacing: 12) {
                    if currentStep > 0 {
                        Button {
                            withAnimation { currentStep -= 1 }
                        } label: {
                            Text("Voltar")
                                .font(.subheadline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(DS.surfaceBg)
                                .foregroundStyle(DS.textPrimary)
                                .cornerRadius(DS.radiusLg)
                        }
                    }

                    Button {
                        if currentStep < totalSteps - 1 {
                            withAnimation { currentStep += 1 }
                        } else {
                            saveAndFinish()
                        }
                    } label: {
                        Text(currentStep < totalSteps - 1 ? "Continuar" : "Começar!")
                            .font(.subheadline.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color(hex: "#4f46e5")!)
                            .foregroundStyle(.white)
                            .cornerRadius(DS.radiusLg)
                    }
                }
                .padding(24)
            }
        }
    }

    // MARK: - Steps

    private var stepIdentidade: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Quem é você?")
                .font(.title2.bold())
                .foregroundStyle(DS.textPrimary)

            Text("Me conta um pouco sobre você para personalizar sua experiência.")
                .font(.subheadline)
                .foregroundStyle(DS.textSecondary)

            OnboardingTextField(label: "Seu nome", text: $nome, placeholder: "Como quer ser chamado?")
            OnboardingTextField(label: "Ocupação", text: $ocupacao, placeholder: "Ex: Estudante, Dev, Designer...")
            OnboardingTextField(label: "Formação", text: $formacao, placeholder: "Ex: Ensino médio, Graduação em...")
        }
    }

    private var stepCognitivo: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Como você aprende?")
                .font(.title2.bold())
                .foregroundStyle(DS.textPrimary)

            let estilos = [
                ("Visual", "eye.fill", "Aprendo vendo diagramas e vídeos"),
                ("Auditivo", "ear.fill", "Aprendo ouvindo e discutindo"),
                ("Leitura", "text.book.closed.fill", "Aprendo lendo e escrevendo"),
                ("Prático", "hammer.fill", "Aprendo fazendo e praticando")
            ]

            ForEach(estilos, id: \.0) { estilo in
                Button {
                    estiloAprendizagem = estilo.0.lowercased()
                    HapticsService.selection()
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: estilo.1)
                            .frame(width: 24)
                            .foregroundStyle(
                                estiloAprendizagem == estilo.0.lowercased()
                                    ? appState.accent : DS.textSecondary
                            )
                        VStack(alignment: .leading, spacing: 2) {
                            Text(estilo.0).font(.subheadline.bold())
                            Text(estilo.2).font(.caption).foregroundStyle(DS.textTertiary)
                        }
                        Spacer()
                        if estiloAprendizagem == estilo.0.lowercased() {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(appState.accent)
                        }
                    }
                    .padding(12)
                    .background(
                        estiloAprendizagem == estilo.0.lowercased()
                            ? appState.accentDimmed : DS.surfaceBg
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: DS.radiusLg)
                            .stroke(
                                estiloAprendizagem == estilo.0.lowercased()
                                    ? appState.accent.opacity(0.3) : DS.border,
                                lineWidth: 1
                            )
                    )
                    .cornerRadius(DS.radiusLg)
                    .foregroundStyle(DS.textPrimary)
                }
            }
        }
    }

    private var stepDesafios: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Seus desafios")
                .font(.title2.bold())
                .foregroundStyle(DS.textPrimary)

            Text("Selecione o que mais te atrapalha.")
                .font(.subheadline)
                .foregroundStyle(DS.textSecondary)

            let opcoes = [
                "Procrastinação", "Falta de foco", "Não saber por onde começar",
                "Esquecimento rápido", "Falta de tempo", "Desmotivação",
                "Excesso de conteúdo", "Ansiedade", "Perfeccionismo"
            ]

            FlowLayout(spacing: 8) {
                ForEach(opcoes, id: \.self) { opcao in
                    let selected = dificuldades.contains(opcao)
                    Button {
                        if selected { dificuldades.removeAll { $0 == opcao } }
                        else { dificuldades.append(opcao) }
                        HapticsService.selection()
                    } label: {
                        Text(opcao)
                            .font(.caption)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(selected ? appState.accentDimmed : DS.surfaceBg)
                            .foregroundStyle(selected ? appState.accent : DS.textPrimary)
                            .overlay(
                                Capsule().stroke(selected ? appState.accent.opacity(0.3) : DS.border, lineWidth: 1)
                            )
                            .clipShape(Capsule())
                    }
                }
            }

            OnboardingTextField(
                label: "Principal queixa",
                text: $principalQueixa,
                placeholder: "O que mais te frustra nos estudos?",
                isMultiline: true
            )
        }
    }

    private var stepRotina: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Sua rotina")
                .font(.title2.bold())
                .foregroundStyle(DS.textPrimary)

            VStack(alignment: .leading, spacing: 10) {
                Text("Horas disponíveis por dia")
                    .font(.caption.bold())
                    .foregroundStyle(DS.textPrimary)

                HStack(spacing: 6) {
                    ForEach(["0.5", "1", "2", "3", "4", "5+"], id: \.self) { h in
                        Button {
                            horasDisponiveis = h
                            HapticsService.selection()
                        } label: {
                            Text("\(h)h")
                                .font(.caption.bold())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(horasDisponiveis == h ? appState.accentDimmed : DS.surfaceBg)
                                .foregroundStyle(horasDisponiveis == h ? appState.accent : DS.textPrimary)
                                .cornerRadius(DS.radiusLg)
                        }
                    }
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("Horário preferido")
                    .font(.caption.bold())
                    .foregroundStyle(DS.textPrimary)

                HStack(spacing: 6) {
                    ForEach([("manha", "Manhã", "sunrise.fill"), ("tarde", "Tarde", "sun.max.fill"),
                             ("noite", "Noite", "moon.fill"), ("madrugada", "Madruga", "moon.stars.fill")], id: \.0) { h in
                        Button {
                            horarioPreferido = h.0
                            HapticsService.selection()
                        } label: {
                            VStack(spacing: 4) {
                                Image(systemName: h.2).font(.callout)
                                Text(h.1).font(.system(size: 10))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(horarioPreferido == h.0 ? appState.accentDimmed : DS.surfaceBg)
                            .foregroundStyle(horarioPreferido == h.0 ? appState.accent : DS.textPrimary)
                            .cornerRadius(DS.radiusLg)
                        }
                    }
                }
            }
        }
    }

    private var stepMotivacao: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Sua motivação")
                .font(.title2.bold())
                .foregroundStyle(DS.textPrimary)

            Text("Por que você quer aprender? Isso vai guiar tudo.")
                .font(.subheadline)
                .foregroundStyle(DS.textSecondary)

            OnboardingTextField(
                label: "Por que quer aprender?",
                text: $porQueAprender,
                placeholder: "Ex: Quero mudar de carreira, passar em um concurso...",
                isMultiline: true
            )

            OnboardingTextField(
                label: "Objetivo de curto prazo",
                text: $objetivoCurto,
                placeholder: "O que quer alcançar nos próximos 3 meses?"
            )
        }
    }

    // MARK: - Save

    private func saveAndFinish() {
        let fields: [(String, String, String)] = [
            (PerfilChave.nome, nome, "identity"),
            (PerfilChave.ocupacao, ocupacao, "identity"),
            (PerfilChave.formacao, formacao, "identity"),
            (PerfilChave.estiloAprendizagem, estiloAprendizagem, "learning"),
            (PerfilChave.dificuldades, dificuldades.joined(separator: ","), "learning"),
            (PerfilChave.horasDisponiveis, horasDisponiveis, "learning"),
            (PerfilChave.horarioPreferido, horarioPreferido, "learning"),
            (PerfilChave.porQueAprender, porQueAprender, "learning"),
            (PerfilChave.principalQueixa, principalQueixa, "learning"),
            (PerfilChave.objetivoCurto, objetivoCurto, "learning"),
        ]

        for (chave, valor, categoria) in fields where !valor.isEmpty {
            modelContext.insert(PerfilAprendiz(chave: chave, valor: valor, categoria: categoria))
        }

        modelContext.insert(Configuracao(chave: ConfigChave.onboardingCompleto, valor: "true"))
        try? modelContext.save()

        HapticsService.success()
        appState.completeOnboarding()
    }
}

// MARK: - Components

struct OnboardingTextField: View {
    let label: String
    @Binding var text: String
    let placeholder: String
    var isMultiline: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption.bold())
                .foregroundStyle(DS.textPrimary)

            if isMultiline {
                TextEditor(text: $text)
                    .frame(minHeight: 80)
                    .padding(8)
                    .scrollContentBackground(.hidden)
                    .background(DS.inputBg)
                    .cornerRadius(DS.radiusLg)
                    .foregroundStyle(DS.textPrimary)
                    .overlay(alignment: .topLeading) {
                        if text.isEmpty {
                            Text(placeholder)
                                .foregroundStyle(DS.textMuted)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 16)
                                .allowsHitTesting(false)
                        }
                    }
            } else {
                TextField(placeholder, text: $text)
                    .textFieldStyle(.plain)
                    .padding(12)
                    .background(DS.inputBg)
                    .cornerRadius(DS.radiusLg)
                    .foregroundStyle(DS.textPrimary)
            }
        }
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(proposal: proposal, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (positions: [CGPoint], size: CGSize) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }
        return (positions, CGSize(width: maxWidth, height: y + rowHeight))
    }
}

#Preview {
    OnboardingView()
        .environmentObject(AppState())
        .modelContainer(for: [PerfilAprendiz.self, Configuracao.self])
}
