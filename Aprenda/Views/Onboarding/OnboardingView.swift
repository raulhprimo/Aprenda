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
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                // Progress bar
                HStack(spacing: 4) {
                    ForEach(0..<totalSteps, id: \.self) { step in
                        Capsule()
                            .fill(step <= currentStep ? Color(hex: "#84cc16")! : Color.white.opacity(0.15))
                            .frame(height: 4)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)

                // Step counter
                Text("Passo \(currentStep + 1) de \(totalSteps)")
                    .font(.caption)
                    .foregroundStyle(.gray)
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
                HStack(spacing: 16) {
                    if currentStep > 0 {
                        Button {
                            withAnimation { currentStep -= 1 }
                        } label: {
                            Text("Voltar")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.white.opacity(0.08))
                                .foregroundStyle(.white)
                                .cornerRadius(12)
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
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(hex: "#84cc16")!)
                            .foregroundStyle(.black)
                            .cornerRadius(12)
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
                .font(.title.bold())
                .foregroundStyle(.white)

            Text("Me conta um pouco sobre você para personalizar sua experiência.")
                .foregroundStyle(.gray)

            OnboardingTextField(label: "Seu nome", text: $nome, placeholder: "Como quer ser chamado?")
            OnboardingTextField(label: "Ocupação", text: $ocupacao, placeholder: "Ex: Estudante, Dev, Designer...")
            OnboardingTextField(label: "Formação", text: $formacao, placeholder: "Ex: Ensino médio, Graduação em...")
        }
    }

    private var stepCognitivo: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Como você aprende?")
                .font(.title.bold())
                .foregroundStyle(.white)

            Text("Entender seu estilo ajuda a otimizar seus estudos.")
                .foregroundStyle(.gray)

            VStack(alignment: .leading, spacing: 12) {
                Text("Estilo de aprendizagem")
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)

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
                            VStack(alignment: .leading) {
                                Text(estilo.0).fontWeight(.medium)
                                Text(estilo.2).font(.caption).foregroundStyle(.gray)
                            }
                            Spacer()
                            if estiloAprendizagem == estilo.0.lowercased() {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Color(hex: "#84cc16")!)
                            }
                        }
                        .padding(12)
                        .background(
                            estiloAprendizagem == estilo.0.lowercased()
                                ? Color(hex: "#84cc16")!.opacity(0.15)
                                : Color.white.opacity(0.05)
                        )
                        .cornerRadius(12)
                        .foregroundStyle(.white)
                    }
                }
            }
        }
    }

    private var stepDesafios: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Seus desafios")
                .font(.title.bold())
                .foregroundStyle(.white)

            Text("Selecione o que mais te atrapalha nos estudos.")
                .foregroundStyle(.gray)

            let opcoes = [
                "Procrastinação", "Falta de foco", "Não saber por onde começar",
                "Esquecimento rápido", "Falta de tempo", "Desmotivação",
                "Excesso de conteúdo", "Ansiedade", "Perfeccionismo"
            ]

            FlowLayout(spacing: 8) {
                ForEach(opcoes, id: \.self) { opcao in
                    let selected = dificuldades.contains(opcao)
                    Button {
                        if selected {
                            dificuldades.removeAll { $0 == opcao }
                        } else {
                            dificuldades.append(opcao)
                        }
                        HapticsService.selection()
                    } label: {
                        Text(opcao)
                            .font(.subheadline)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(selected ? Color(hex: "#84cc16")!.opacity(0.2) : Color.white.opacity(0.05))
                            .foregroundStyle(selected ? Color(hex: "#84cc16")! : .white)
                            .overlay(
                                Capsule()
                                    .stroke(selected ? Color(hex: "#84cc16")! : .clear, lineWidth: 1)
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
                .font(.title.bold())
                .foregroundStyle(.white)

            Text("Vamos encaixar os estudos na sua vida.")
                .foregroundStyle(.gray)

            VStack(alignment: .leading, spacing: 12) {
                Text("Horas disponíveis por dia")
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)

                let horas = ["0.5", "1", "2", "3", "4", "5+"]
                HStack(spacing: 8) {
                    ForEach(horas, id: \.self) { h in
                        Button {
                            horasDisponiveis = h
                            HapticsService.selection()
                        } label: {
                            Text("\(h)h")
                                .font(.subheadline.bold())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    horasDisponiveis == h
                                        ? Color(hex: "#84cc16")!.opacity(0.2)
                                        : Color.white.opacity(0.05)
                                )
                                .foregroundStyle(horasDisponiveis == h ? Color(hex: "#84cc16")! : .white)
                                .cornerRadius(10)
                        }
                    }
                }
            }

            VStack(alignment: .leading, spacing: 12) {
                Text("Horário preferido")
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)

                let horarios = [
                    ("manha", "Manhã", "sunrise.fill"),
                    ("tarde", "Tarde", "sun.max.fill"),
                    ("noite", "Noite", "moon.fill"),
                    ("madrugada", "Madrugada", "moon.stars.fill")
                ]

                HStack(spacing: 8) {
                    ForEach(horarios, id: \.0) { h in
                        Button {
                            horarioPreferido = h.0
                            HapticsService.selection()
                        } label: {
                            VStack(spacing: 6) {
                                Image(systemName: h.2)
                                Text(h.1).font(.caption)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                horarioPreferido == h.0
                                    ? Color(hex: "#84cc16")!.opacity(0.2)
                                    : Color.white.opacity(0.05)
                            )
                            .foregroundStyle(horarioPreferido == h.0 ? Color(hex: "#84cc16")! : .white)
                            .cornerRadius(10)
                        }
                    }
                }
            }
        }
    }

    private var stepMotivacao: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Sua motivação")
                .font(.title.bold())
                .foregroundStyle(.white)

            Text("Por que você quer aprender? Isso vai guiar tudo.")
                .foregroundStyle(.gray)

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
            let perfil = PerfilAprendiz(chave: chave, valor: valor, categoria: categoria)
            modelContext.insert(perfil)
        }

        let config = Configuracao(chave: ConfigChave.onboardingCompleto, valor: "true")
        modelContext.insert(config)

        try? modelContext.save()

        HapticsService.success()
        appState.completeOnboarding()
    }
}

// MARK: - Subcomponents

struct OnboardingTextField: View {
    let label: String
    @Binding var text: String
    let placeholder: String
    var isMultiline: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.subheadline.bold())
                .foregroundStyle(.white)

            if isMultiline {
                TextEditor(text: $text)
                    .frame(minHeight: 80)
                    .padding(8)
                    .scrollContentBackground(.hidden)
                    .background(Color.white.opacity(0.08))
                    .cornerRadius(12)
                    .foregroundStyle(.white)
                    .overlay(alignment: .topLeading) {
                        if text.isEmpty {
                            Text(placeholder)
                                .foregroundStyle(.gray.opacity(0.5))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 16)
                                .allowsHitTesting(false)
                        }
                    }
            } else {
                TextField(placeholder, text: $text)
                    .textFieldStyle(.plain)
                    .padding()
                    .background(Color.white.opacity(0.08))
                    .cornerRadius(12)
                    .foregroundStyle(.white)
            }
        }
    }
}

// MARK: - FlowLayout

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrange(proposal: proposal, subviews: subviews)
        return result.size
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
