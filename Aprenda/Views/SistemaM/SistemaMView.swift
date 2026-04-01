import SwiftUI
import SwiftData

struct SistemaMView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(filter: #Predicate<Area> { $0.ativa == true }, sort: \Area.nome)
    private var areas: [Area]

    @State private var estabilidade: Double = 50
    @State private var crescimento: Double = 35
    @State private var curiosidade: Double = 15

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Explanation
                VStack(spacing: 12) {
                    Text("Sistema M")
                        .font(.title2.bold())
                        .foregroundStyle(.white)

                    Text("Organize seus estudos em 3 pilares\npara equilibrar seu aprendizado.")
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.gray)
                }

                // Pillar allocation
                VStack(spacing: 16) {
                    PilarSlider(
                        pilar: .estabilidade,
                        value: $estabilidade,
                        description: "Base financeira e profissional"
                    )
                    PilarSlider(
                        pilar: .crescimento,
                        value: $crescimento,
                        description: "Construindo o futuro"
                    )
                    PilarSlider(
                        pilar: .curiosidade,
                        value: $curiosidade,
                        description: "Hobbies e interesses"
                    )
                }
                .padding()
                .background(Color.white.opacity(0.05))
                .cornerRadius(16)

                // Visual breakdown
                HStack(spacing: 4) {
                    Rectangle()
                        .fill(Color.blue)
                        .frame(width: CGFloat(estabilidade / 100) * (UIScreen.main.bounds.width - 48))
                    Rectangle()
                        .fill(Color(hex: "#84cc16")!)
                        .frame(width: CGFloat(crescimento / 100) * (UIScreen.main.bounds.width - 48))
                    Rectangle()
                        .fill(Color.purple)
                        .frame(width: CGFloat(curiosidade / 100) * (UIScreen.main.bounds.width - 48))
                }
                .frame(height: 12)
                .cornerRadius(6)

                // Areas by pillar
                ForEach(Pilar.allCases, id: \.self) { pilar in
                    let pilarAreas = areas.filter { $0.pilar == pilar.rawValue }

                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: pilar.icon)
                                .foregroundStyle(pilarColor(pilar))
                            Text(pilar.label)
                                .font(.headline)
                                .foregroundStyle(.white)
                            Spacer()
                            Text("\(pilarAreas.count) assuntos")
                                .font(.caption)
                                .foregroundStyle(.gray)
                        }

                        if pilarAreas.isEmpty {
                            Text("Arraste assuntos para este pilar")
                                .font(.caption)
                                .foregroundStyle(.gray)
                                .padding(.vertical, 8)
                        }

                        ForEach(pilarAreas) { area in
                            HStack(spacing: 8) {
                                Image(systemName: area.icone)
                                    .foregroundStyle(area.corUI)
                                Text(area.nome)
                                    .foregroundStyle(.white)
                            }
                            .font(.subheadline)
                        }

                        // Unassigned areas for this section
                        let unassigned = areas.filter { $0.pilar == nil }
                        if !unassigned.isEmpty {
                            Menu {
                                ForEach(unassigned) { area in
                                    Button {
                                        assignPilar(area: area, pilar: pilar)
                                    } label: {
                                        Label(area.nome, systemImage: area.icone)
                                    }
                                }
                            } label: {
                                Label("Adicionar assunto", systemImage: "plus.circle")
                                    .font(.caption)
                                    .foregroundStyle(pilarColor(pilar))
                            }
                        }
                    }
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(16)
                }
            }
            .padding()
        }
        .background(Color.black)
        .navigationTitle("Sistema M")
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private func pilarColor(_ pilar: Pilar) -> Color {
        switch pilar {
        case .estabilidade: return .blue
        case .crescimento: return Color(hex: "#84cc16")!
        case .curiosidade: return .purple
        }
    }

    private func assignPilar(area: Area, pilar: Pilar) {
        area.pilar = pilar.rawValue
        area.atualizadaEm = Date()
        try? modelContext.save()
        HapticsService.medium()
    }
}

struct PilarSlider: View {
    let pilar: Pilar
    @Binding var value: Double
    let description: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: pilar.icon)
                Text(pilar.label)
                    .font(.subheadline.bold())
                Spacer()
                Text("\(Int(value))%")
                    .font(.subheadline.bold())
                    .foregroundStyle(color)
            }
            .foregroundStyle(.white)

            Slider(value: $value, in: 0...100, step: 5)
                .tint(color)

            Text(description)
                .font(.caption)
                .foregroundStyle(.gray)
        }
    }

    private var color: Color {
        switch pilar {
        case .estabilidade: return .blue
        case .crescimento: return Color(hex: "#84cc16")!
        case .curiosidade: return .purple
        }
    }
}

#Preview {
    NavigationStack {
        SistemaMView()
    }
    .modelContainer(for: [Area.self])
}
