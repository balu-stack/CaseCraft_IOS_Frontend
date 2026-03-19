import SwiftUI

struct ForgotPasswordView: View {

    @EnvironmentObject private var appState: AppState
    @Binding var path: NavigationPath

    @State private var email = ""
    @State private var otp = ""

    @State private var otpSent = false
    @State private var isLoading = false

    @State private var showAlert = false
    @State private var alertMsg = ""

    var body: some View {

        ZStack {

            LinearGradient(
                colors: [
                    Color(red: 24/255, green: 28/255, blue: 66/255),
                    Color(red: 45/255, green: 88/255, blue: 166/255),
                    Color(red: 80/255, green: 180/255, blue: 200/255)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 18) {

                Text("Forgot Password")
                    .font(.title.bold())
                    .foregroundColor(.white)

                HStack {
                    Image(systemName: "envelope.fill")
                        .foregroundColor(.white)

                    TextField("Enter your email", text: $email)
                        .foregroundColor(.white)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                        .keyboardType(.emailAddress)
                }
                .modifier(GlassInputStyle())

                if otpSent {
                    VStack(spacing: 10) {

                        HStack {
                            Image(systemName: "number.circle.fill")
                                .foregroundColor(.white)

                            TextField("Enter OTP", text: $otp)
                                .keyboardType(.numberPad)
                                .textContentType(.oneTimeCode)
                                .foregroundColor(.white)
                        }
                        .modifier(GlassInputStyle())

                        Button("Resend OTP") {
                            Task { await sendOtp() }
                        }
                        .font(.footnote.weight(.semibold))
                        .foregroundColor(.white.opacity(0.95))
                        .disabled(isLoading)
                        .opacity(isLoading ? 0.7 : 1.0)
                    }
                }

                Button {
                    if otpSent {
                        Task { await verifyOtpAndGoNext() }
                    } else {
                        Task { await sendOtp() }
                    }
                } label: {
                    HStack(spacing: 10) {
                        if isLoading { ProgressView().tint(.black) }
                        Text(isLoading ? "Please wait..." : (otpSent ? "Verify OTP" : "Send OTP"))
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                }
                .background(.white)
                .foregroundColor(.black)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .disabled(isLoading)
            }
            .padding(18)
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(for: AuthRoute.self) { route in
            if case .resetPassword(let email, let otp) = route {
                ResetPasswordView(email: email, otp: otp, path: $path)
                    .environmentObject(appState)
            }
        }
        .alert("CaseCraft", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMsg)
        }
    }

    // MARK: - Backend Calls

    private func sendOtp() async {
        let trimmed = email.trimmedLower
        guard trimmed.contains("@"), trimmed.contains(".") else {
            await MainActor.run { showMsg("Enter a valid email") }
            return
        }

        await MainActor.run { isLoading = true }
        do {
            let res = try await DoctorForgotAPI.shared.sendOtp(email: trimmed)

            await MainActor.run {
                isLoading = false
                otpSent = res.status.lowercased() == "success"
                otp = ""
                showMsg(res.message)
            }
        } catch {
            await MainActor.run {
                isLoading = false
                showMsg("Server error: \(error.localizedDescription)")
            }
        }
    }

    private func verifyOtpAndGoNext() async {
        let trimmedEmail = email.trimmedLower
        let code = otp.trimmingCharacters(in: .whitespacesAndNewlines)

        guard code.count == 6, code.allSatisfy(\.isNumber) else {
            await MainActor.run { showMsg("Enter 6-digit OTP") }
            return
        }

        await MainActor.run { isLoading = true }
        do {
            let res = try await DoctorForgotAPI.shared.verifyOtp(email: trimmedEmail, otp: code)

            await MainActor.run {
                isLoading = false
                showMsg(res.message)

                if res.status.lowercased() == "success" {
                    path.append(AuthRoute.resetPassword(email: trimmedEmail, otp: code))
                }
            }
        } catch {
            await MainActor.run {
                isLoading = false
                showMsg("Server error: \(error.localizedDescription)")
            }
        }
    }

    // ✅ Keep this OUTSIDE other functions
    private func showMsg(_ text: String) {
        alertMsg = text
        showAlert = true
    }
}

// MARK: - Glass Style
private struct GlassInputStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .background(.white.opacity(0.14))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(.white.opacity(0.22), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

private extension String {
    var trimmedLower: String {
        trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
}
