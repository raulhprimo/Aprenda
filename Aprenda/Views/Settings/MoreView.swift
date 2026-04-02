import SwiftUI

struct MoreView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        NavigationStack {
            ZStack {
                DS.bg.ignoresSafeArea()

                List {
                    Section {
                        NavigationLink {
                            ProfileView()
                        } label: {
                            MoreRow(icon: "person.fill", title: "Meu Perfil", color: .blue)
                        }

                        NavigationLink {
                            AnalyticsView()
                        } label: {
                            MoreRow(icon: "chart.bar.fill", title: "Analytics", color: .purple)
                        }

                        NavigationLink {
                            DiagnosticoView()
                        } label: {
                            MoreRow(icon: "brain.fill", title: "Diagnóstico", color: .orange)
                        }

                        NavigationLink {
                            SistemaMView()
                        } label: {
                            MoreRow(icon: "target", title: "Sistema M", color: .cyan)
                        }
                    }
                    .listRowBackground(DS.surfaceBg)

                    Section {
                        NavigationLink {
                            SettingsView()
                        } label: {
                            MoreRow(icon: "gearshape.fill", title: "Configurações", color: .gray)
                        }

                        // Theme picker inline
                        VStack(alignment: .leading, spacing: 12) {
                            MoreRow(icon: "paintbrush.fill", title: "Cor do tema", color: appState.accent)

                            HStack(spacing: 10) {
                                ForEach(AppTheme.allCases) { theme in
                                    Button {
                                        appState.setTheme(theme)
                                        HapticsService.selection()
                                    } label: {
                                        Circle()
                                            .fill(theme.swatch)
                                            .frame(width: 28, height: 28)
                                            .overlay(
                                                Circle()
                                                    .stroke(.white.opacity(appState.currentTheme == theme ? 0.5 : 0), lineWidth: 2)
                                            )
                                            .scaleEffect(appState.currentTheme == theme ? 1.15 : 1.0)
                                    }
                                }
                            }
                            .padding(.leading, 46)
                        }
                    }
                    .listRowBackground(DS.surfaceBg)
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Mais")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}

struct MoreRow: View {
    let icon: String
    let title: String
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.callout)
                .foregroundStyle(.white)
                .frame(width: 30, height: 30)
                .background(color)
                .cornerRadius(DS.radiusMd)

            Text(title)
                .font(.subheadline)
                .foregroundStyle(DS.textPrimary)
        }
    }
}

#Preview {
    MoreView()
        .environmentObject(AppState())
}
