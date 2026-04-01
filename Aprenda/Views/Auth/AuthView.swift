import SwiftUI
import AuthenticationServices

struct AuthView: View {
    @EnvironmentObject var appState: AppState
    @State private var email = ""
    @State private var password = ""
    @State private var isSignUp = false
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showError = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 32) {
                    Spacer().frame(height: 60)

                    // Logo
                    VStack(spacing: 12) {
                        Image(systemName: "brain.head.profile")
                            .font(.system(size: 56))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(hex: "#84cc16")!, Color(hex: "#22c55e")!],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )

                        Text("Aprenda")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)

                        Text(isSignUp ? "Crie sua conta" : "Bem-vindo de volta")
                            .font(.subheadline)
                            .foregroundStyle(.gray)
                    }

                    // Sign in with Apple
                    SignInWithAppleButton(.signIn) { request in
                        request.requestedScopes = [.fullName, .email]
                    } onCompletion: { result in
                        handleAppleSignIn(result)
                    }
                    .signInWithAppleButtonStyle(.white)
                    .frame(height: 50)
                    .cornerRadius(12)
                    .padding(.horizontal, 32)

                    // Divider
                    HStack {
                        Rectangle().frame(height: 1).foregroundStyle(.gray.opacity(0.3))
                        Text("ou")
                            .font(.caption)
                            .foregroundStyle(.gray)
                        Rectangle().frame(height: 1).foregroundStyle(.gray.opacity(0.3))
                    }
                    .padding(.horizontal, 32)

                    // Email + Password
                    VStack(spacing: 16) {
                        TextField("Email", text: $email)
                            .textFieldStyle(.plain)
                            .keyboardType(.emailAddress)
                            .textContentType(.emailAddress)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                            .padding()
                            .background(Color.white.opacity(0.08))
                            .cornerRadius(12)
                            .foregroundStyle(.white)

                        SecureField("Senha", text: $password)
                            .textFieldStyle(.plain)
                            .textContentType(isSignUp ? .newPassword : .password)
                            .padding()
                            .background(Color.white.opacity(0.08))
                            .cornerRadius(12)
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 32)

                    // Submit button
                    Button {
                        handleEmailAuth()
                    } label: {
                        HStack {
                            if isLoading {
                                ProgressView()
                                    .tint(.black)
                            }
                            Text(isSignUp ? "Criar conta" : "Entrar")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#84cc16")!)
                        .foregroundStyle(.black)
                        .cornerRadius(12)
                    }
                    .disabled(isLoading || email.isEmpty || password.isEmpty)
                    .padding(.horizontal, 32)

                    // Toggle sign up / sign in
                    Button {
                        withAnimation { isSignUp.toggle() }
                    } label: {
                        Text(isSignUp ? "Já tem conta? **Entrar**" : "Não tem conta? **Criar**")
                            .font(.subheadline)
                            .foregroundStyle(.gray)
                    }

                    Spacer()
                }
            }
        }
        .alert("Erro", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "Erro desconhecido")
        }
    }

    private func handleEmailAuth() {
        isLoading = true
        // TODO: Integrate with Supabase Auth
        // For now, simulate auth
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            isLoading = false
            appState.signIn(userId: email, token: "local-token-\(UUID().uuidString)")
        }
    }

    private func handleAppleSignIn(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let auth):
            if let credential = auth.credential as? ASAuthorizationAppleIDCredential {
                let userId = credential.user
                appState.signIn(userId: userId, token: "apple-\(userId)")
            }
        case .failure(let error):
            errorMessage = error.localizedDescription
            showError = true
        }
    }
}

#Preview {
    AuthView()
        .environmentObject(AppState())
}
