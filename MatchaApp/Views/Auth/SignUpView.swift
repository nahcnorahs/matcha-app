import SwiftUI

struct SignUpView: View {
    @State private var vm = AuthViewModel()
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            Color.warmSand.ignoresSafeArea()
            VStack(spacing: 24) {
                Spacer()

                Text("Join the community")
                    .font(.matchaTitle)
                    .foregroundStyle(Color.clayBrown)

                VStack(spacing: 12) {
                    TextField("Username", text: $vm.username)
                        .textInputAutocapitalization(.never)
                        .matchaTextField()
                    TextField("Email", text: $vm.email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .matchaTextField()
                    SecureField("Password (min 6 characters)", text: $vm.password)
                        .matchaTextField()
                }

                if let error = vm.errorMessage {
                    Text(error)
                        .font(.matchaCaption)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                }

                Button {
                    Task { await vm.signUp() }
                } label: {
                    Group {
                        if vm.isLoading {
                            ProgressView().tint(.white)
                        } else {
                            Text("Create account")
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

                Button("Already have an account? Sign in") { dismiss() }
                    .font(.matchaCaption)
                    .foregroundStyle(Color.stoneGrey)

                Spacer()
            }
            .padding(24)
        }
    }
}
