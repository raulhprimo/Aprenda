import SwiftUI
import SwiftData

struct SistemaMView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext

    @Query(filter: #Predicate<Area> { $0.ativa == true }, sort: \Area.nome)
    private var areas: [Area]

    @State private var estabilidade: Double = 50
    @State private var crescimento: Double = 35
    @State private var curiosidade: Double = 15

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                VStack(spacing: 8) {
                    Image(systemName: "target")
                        .font(.system(size: 36))
                        .foregroundStyle(.cyan)

                    Text("Sistema M")
                        .font(.title3.bold())
                        .foregroundStyle(DS.textPrimary)

                    Text("Organize seus estudos em 3 pilares\npara equilibrar seu aprendizado.")
                        .multilineTextAlignment(.center)
                        .font(.caption)
                        .foregroundStyle(DS.textSecondary)
                }

                // Allocation sliders
                VStack(spacing: 14) {
                    PilarSlider(pilar: .estabilidade, value: $estabilidade, accent: appState.accent)
                    PilarSlider(pilar: .crescimento, value: $crescimento, accent: appState.accent)
                    PilarSlider(pilar: .curiosidade, value: $curiosidade, accent: appState.accent)
                }
                .padding(16)
                .background(DS.surfaceBg)
                .overlay(RoundedRectangle(cornerRadius: DS.radiusXl).stroke(DS.border))
                .cornerRadius(DS.radiusXl)

                // Visual bar
                GeometryReader { geo in
                    let total = max(estabilidade + crescimento + curiosidade, 1)
                    HStack(spacing: 3) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.blue)
                            .frame(width: geo.size.width * CGFloat(estabilidade / total))
                        RoundedRectangle(cornerRadius: 4)
                            .fill(appState.accent)
                            .frame(width: geo.size.width * CGFloat(crescimento / total))
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.purple)
                            .frame(width: geo.size.width * CGFloat(curiosidade / total))
                    }
                }
                .frame(height: 10)

                // Areas by pillar
                ForEach(Pilar.allCases, id: \.self) { pilar in
                    pilarSection(pilar)
                }
            }
            .padding()
        }
        .background(DS.bg)
        .navigationTitle("Sistema M")
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private func pilarSection(_ pilar: Pilar) -> some View {
        let pilarAreas = areas.filter { $0.pilar == pilar.rawValue }
        let unassigned = areas.filter { $0.pilar == nil }

        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: pilar.icon)
                    .foregroundStyle(pilarColor(pilar))
                Text(pilar.label)
                    .font(.subheadline.bold())
                    .foregroundStyle(DS.textPrimary)
                Spacer()
                Text("\(pilarAreas.count)")
                    .font(.caption)
                    .foregroundStyle(DS.textTertiary)
            }

            if pilarAreas.isEmpty {
                Text("Nenhum assunto neste pilar")
                    .font(.caption)
                    .foregroundStyle(DS.textMuted)
            }

            ForEach(pilarAreas) { area in
                HStack(spacing: 8) {
                    Circle().fill(area.corUI).frame(width: 6, height: 6)
                    Text(area.nome).font(.caption).foregroundStyle(DS.textPrimary)
                }
            }

            if !unassigned.isEmpty {
                Menu {
                    ForEach(unassigned) { area in
                        Button {
                            area.pilar = pilar.rawValue
                            area.atualizadaEm = Date()
                            try? modelContext.save()
                            HapticsService.medium()
                        } label: {
                            Label(area.nome, systemImage: "plus.circle")
                        }
                    }
                } label: {
                    Label("Adicionar", systemImage: "plus.circle")
                        .font(.caption)
                        .foregroundStyle(pilarColor(pilar))
                }
            }
        }
        .padding(16)
        .background(DS.surfaceBg)
        .overlay(RoundedRectangle(cornerRadius: DS.radiusXl).stroke(DS.border))
        .cornerRadius(DS.radiusXl)
    }

    private func pilarColor(_ pilar: Pilar) -> Color {
        switch pilar {
        case .estabilidade: return .blue
        case .crescimento: return appState.accent
        case .curiosidade: return .purple
        }
    }
}

struct PilarSlider: View {
    let pilar: Pilar
    @Binding var value: Double
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: pilar.icon).font(.caption)
                Text(pilar.label).font(.caption.bold())
                Spacer()
                Text("\(Int(value))%").font(.caption.bold()).foregroundStyle(color)
            }
            .foregroundStyle(DS.textPrimary)

            Slider(value: $value, in: 0...100, step: 5)
                .tint(color)
        }
    }

    private var color: Color {
        switch pilar {
        case .estabilidade: return .blue
        case .crescimento: return accent
        case .curiosidade: return .purple
        }
    }
}

#Preview {
    NavigationStack { SistemaMView() }
        .environmentObject(AppState())
        .modelContainer(for: [Area.self])
}
