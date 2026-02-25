import SwiftUI

struct LoginView: View {
    @State private var vm = AuthViewModel()
    @State private var showSignUp = false

    var body: some View {
        ZStack {
            Color.warmSand.ignoresSafeArea()
            VStack(spacing: 32) {
                Spacer()

                Text("matcha")
                    .font(.matchaHero)
                    .foregroundStyle(Color.matchaOlive)

                VStack(spacing: 12) {
                    TextField("Email", text: $vm.email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .matchaTextField()
                    SecureField("Password", text: $vm.password)
                        .matchaTextField()
                }

                if let error = vm.errorMessage {
                    Text(error)
                        .font(.matchaCaption)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                }

                Button {
                    Task { await vm.signIn() }
                } label: {
                    Group {
                        if vm.isLoading {
                            ProgressView().tint(.white)
                        } else {
                            Text("Sign in")
                                .font(.matchaHeadline)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(Color.matchaOlive)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .disabled(vm.isLoading)

                Button("Create account") { showSignUp = true }
                    .font(.matchaBody)
                    .foregroundStyle(Color.clayBrown)

                Spacer()
            }
            .padding(24)
        }
        .sheet(isPresented: $showSignUp) { SignUpView() }
    }
}

extension View {
    func matchaTextField() -> some View {
        self
            .padding(14)
            .background(Color.white.opacity(0.6))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .font(.matchaBody)
            .foregroundStyle(Color.clayBrown)
            .autocorrectionDisabled()
    }
}
