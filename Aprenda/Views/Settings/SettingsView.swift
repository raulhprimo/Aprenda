import SwiftUI

struct SettingsView: View {
    @AppStorage("pomodoroDuration") private var pomodoroDuration = 25
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @EnvironmentObject var appState: AppState

    var body: some View {
        ZStack {
            DS.bg.ignoresSafeArea()

            List {
                Section("Timer Pomodoro") {
                    Picker("Duração padrão", selection: $pomodoroDuration) {
                        ForEach([15, 20, 25, 30, 45, 60], id: \.self) { min in
                            Text("\(min) minutos").tag(min)
                        }
                    }
                    .foregroundStyle(DS.textPrimary)
                }
                .listRowBackground(DS.surfaceBg)

                Section("Notificações") {
                    Toggle("Lembrete de revisão", isOn: $notificationsEnabled)
                        .tint(appState.accent)
                        .foregroundStyle(DS.textPrimary)
                        .onChange(of: notificationsEnabled) { _, enabled in
                            if enabled {
                                Task { await NotificationService.shared.requestPermission() }
                            }
                        }
                }
                .listRowBackground(DS.surfaceBg)

                Section("Sobre") {
                    HStack {
                        Text("Versão").foregroundStyle(DS.textPrimary)
                        Spacer()
                        Text("1.0.0").foregroundStyle(DS.textTertiary)
                    }
                    HStack {
                        Text("Stack").foregroundStyle(DS.textPrimary)
                        Spacer()
                        Text("SwiftUI + SwiftData").foregroundStyle(DS.textTertiary)
                    }
                }
                .listRowBackground(DS.surfaceBg)

                Section {
                    Button {
                        appState.signOut()
                    } label: {
                        HStack {
                            Spacer()
                            Text("Sair da conta")
                                .foregroundStyle(DS.destructive)
                            Spacer()
                        }
                    }
                }
                .listRowBackground(DS.destructive.opacity(0.1))
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
        }
        .navigationTitle("Configurações")
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
    .environmentObject(AppState())
}
