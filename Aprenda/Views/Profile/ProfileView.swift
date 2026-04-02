import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var appState: AppState
    @State private var perfil: [String: String] = [:]

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Avatar
                VStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: DS.radius2xl)
                            .fill(appState.accentDimmed)
                            .frame(width: 80, height: 80)

                        Text(initials)
                            .font(.system(size: 32, weight: .bold))
                            .foregroundStyle(appState.accent)
                    }

                    Text(perfil[PerfilChave.nome] ?? "")
                        .font(.title2.bold())
                        .foregroundStyle(DS.textPrimary)

                    if let ocupacao = perfil[PerfilChave.ocupacao], !ocupacao.isEmpty {
                        Text(ocupacao)
                            .font(.subheadline)
                            .foregroundStyle(DS.textSecondary)
                    }
                }

                ProfileSection(title: "Identidade") {
                    ProfileField(label: "Nome", value: perfil[PerfilChave.nome])
                    ProfileField(label: "Ocupação", value: perfil[PerfilChave.ocupacao])
                    ProfileField(label: "Formação", value: perfil[PerfilChave.formacao])
                }

                ProfileSection(title: "Aprendizagem") {
                    ProfileField(label: "Estilo", value: perfil[PerfilChave.estiloAprendizagem]?.capitalized)
                    ProfileField(label: "Horas/dia", value: perfil[PerfilChave.horasDisponiveis].map { "\($0)h" })
                    ProfileField(label: "Horário", value: perfil[PerfilChave.horarioPreferido]?.capitalized)
                    ProfileField(label: "Dificuldades", value: perfil[PerfilChave.dificuldades]?.replacingOccurrences(of: ",", with: ", "))
                }

                ProfileSection(title: "Motivação") {
                    ProfileField(label: "Por quê", value: perfil[PerfilChave.porQueAprender])
                    ProfileField(label: "Objetivo", value: perfil[PerfilChave.objetivoCurto])
                    ProfileField(label: "Queixa", value: perfil[PerfilChave.principalQueixa])
                }

                Button {
                    appState.signOut()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                        Text("Sair da conta")
                    }
                    .font(.subheadline)
                    .foregroundStyle(DS.destructive)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(DS.destructive.opacity(0.1))
                    .cornerRadius(DS.radiusLg)
                }
            }
            .padding()
        }
        .background(DS.bg)
        .navigationTitle("Meu Perfil")
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear { loadPerfil() }
    }

    private var initials: String {
        let name = perfil[PerfilChave.nome] ?? "R"
        let parts = name.split(separator: " ")
        if parts.count >= 2 {
            return "\(parts[0].prefix(1))\(parts[1].prefix(1))".uppercased()
        }
        return String(name.prefix(2)).uppercased()
    }

    private func loadPerfil() {
        let descriptor = FetchDescriptor<PerfilAprendiz>()
        guard let items = try? modelContext.fetch(descriptor) else { return }
        perfil = Dictionary(uniqueKeysWithValues: items.map { ($0.chave, $0.valor) })
    }
}

struct ProfileSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.subheadline.bold())
                .foregroundStyle(DS.textPrimary)

            VStack(spacing: 6) { content() }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DS.surfaceBg)
        .overlay(RoundedRectangle(cornerRadius: DS.radiusXl).stroke(DS.border))
        .cornerRadius(DS.radiusXl)
    }
}

struct ProfileField: View {
    let label: String
    let value: String?

    var body: some View {
        if let value, !value.isEmpty {
            HStack(alignment: .top, spacing: 8) {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(DS.textTertiary)
                    .frame(width: 80, alignment: .leading)
                Text(value)
                    .font(.caption)
                    .foregroundStyle(DS.textPrimary)
                Spacer()
            }
        }
    }
}

#Preview {
    NavigationStack { ProfileView() }
        .environmentObject(AppState())
        .modelContainer(for: [PerfilAprendiz.self])
}
