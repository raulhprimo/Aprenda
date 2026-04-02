import SwiftUI

struct SplashView: View {
    @State private var scale = 0.6
    @State private var opacity = 0.0
    @State private var subtitleOpacity = 0.0
    @State private var pathOffset: CGFloat = 0

    var body: some View {
        ZStack {
            DS.bg.ignoresSafeArea()

            VStack(spacing: 20) {
                // Logo mark — "A" path icon inspired by web logo
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(hex: "#4f46e5")!)
                        .frame(width: 80, height: 80)

                    // Stylized "A" as learning path
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 40, weight: .medium))
                        .foregroundStyle(.white)
                }
                .scaleEffect(scale)

                Text("Aprenda")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .tracking(-1)
                    .foregroundStyle(DS.textPrimary)
                    .scaleEffect(scale)

                Text("Seu companheiro de estudos")
                    .font(.subheadline)
                    .foregroundStyle(DS.textSecondary)
                    .opacity(subtitleOpacity)
            }
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
                scale = 1.0
                opacity = 1.0
            }
            withAnimation(.easeIn(duration: 0.5).delay(0.6)) {
                subtitleOpacity = 1.0
            }
        }
    }
}

#Preview {
    SplashView()
}
