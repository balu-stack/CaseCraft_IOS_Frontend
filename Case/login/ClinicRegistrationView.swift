import SwiftUI

struct ClinicRegistrationView: View {

    @EnvironmentObject private var appState: AppState

    // Fields
    @State private var clinicName = ""
    @State private var phone = ""
    @State private var email = ""
    @State private var address = ""
    @State private var city = ""
    @State private var state = ""
    @State private var pincode = ""

    @State private var password = ""
    @State private var showPassword = false

    @State private var agree = false
    @State private var isSubmitting = false

    @State private var showAlert = false
    @State private var alertMsg = ""

    // ✅ store result
    @State private var lastStatus: String = ""
    @State private var lastClinicId: String? = nil

    var body: some View {

        ZStack {

            // Background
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

            VStack(spacing: 0) {

                // Top row: Back button (fixed)
                HStack {
                    Button {
                        appState.screen = .landing
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "chevron.left")
                                .font(.subheadline.weight(.semibold))
                            Text("Back")
                                .font(.subheadline.weight(.semibold))
                        }
                        .foregroundColor(.white.opacity(0.95))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(.white.opacity(0.16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(.white.opacity(0.22), lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)

                    Spacer()
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)

                Spacer(minLength: 10)

                // Center icon
                ZStack {
                    Circle()
                        .fill(.white.opacity(0.18))
                        .frame(width: 74, height: 74)

                    Image(systemName: "building.2.crop.circle")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundColor(.white)
                }
                .padding(.top, 6)

                Text("Enter clinic details. Clinic ID will be generated automatically.")
                    .font(.footnote)
                    .foregroundColor(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 22)
                    .padding(.top, 10)

                // Card (fixed)
                VStack(spacing: 12) {

                    glassField(icon: "cross.case.fill", placeholder: "Clinic Name", text: $clinicName)
                    glassField(icon: "phone.fill", placeholder: "Clinic Phone", text: $phone, keyboard: .phonePad)
                    glassField(icon: "envelope.fill", placeholder: "Clinic Email", text: $email, keyboard: .emailAddress)

                    glassField(icon: "location.fill", placeholder: "Address", text: $address)
                    glassField(icon: "building.2.fill", placeholder: "City", text: $city)
                    glassField(icon: "map.fill", placeholder: "State", text: $state)
                    glassField(icon: "number.circle.fill", placeholder: "Pincode", text: $pincode, keyboard: .numberPad)

                    passwordField

                    // Terms row
                    Button {
                        agree.toggle()
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: agree ? "checkmark.square.fill" : "square")
                                .foregroundColor(.white.opacity(0.95))

                            Text("I agree to the Terms & Privacy Policy")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.9))

                            Spacer()
                        }
                        .padding(.top, 2)
                    }
                    .buttonStyle(.plain)

                    // Register button
                    Button {
                        submitRegistration()
                    } label: {
                        HStack(spacing: 10) {
                            if isSubmitting {
                                ProgressView().tint(.black)
                            } else {
                                Image(systemName: "checkmark.seal.fill")
                            }

                            Text(isSubmitting ? "Registering..." : "Register")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(.white)
                        .foregroundColor(.black)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .disabled(!isValid || isSubmitting)
                    .opacity(!isValid ? 0.7 : 1.0)

                }
                .padding(16)
                .background(.white.opacity(0.16))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(.white.opacity(0.22), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .padding(.horizontal, 18)
                .padding(.top, 12)

                Spacer()
            }
        }
        .alert("CaseCraft", isPresented: $showAlert) {
            Button("OK") {
                // ✅ on success, go back to landing
                if lastStatus == "success" {
                    appState.screen = .landing
                }
            }
        } message: {
            Text(alertMsg)
        }
    }

    // MARK: - Password Field
    private var passwordField: some View {
        HStack(spacing: 12) {
            Image(systemName: "lock.fill")
                .foregroundColor(.white.opacity(0.9))

            Group {
                if showPassword {
                    TextField("Create Password", text: $password)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                } else {
                    SecureField("Create Password", text: $password)
                }
            }
            .foregroundColor(.white)

            Button {
                showPassword.toggle()
            } label: {
                Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                    .foregroundColor(.white.opacity(0.85))
            }
        }
        .modifier(GlassInputStyle())
    }

    // MARK: - Glass Field
    private func glassField(
        icon: String,
        placeholder: String,
        text: Binding<String>,
        keyboard: UIKeyboardType = .default
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.white.opacity(0.9))

            TextField(placeholder, text: text)
                .keyboardType(keyboard)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
                .foregroundColor(.white)
        }
        .modifier(GlassInputStyle())
    }

    // MARK: - Validation
    private var isValid: Bool {
        !clinicName.trimmed.isEmpty &&
        phoneDigits.count >= 10 &&
        email.trimmed.contains("@") &&
        !city.trimmed.isEmpty &&
        !state.trimmed.isEmpty &&
        pincode.trimmed.count >= 5 &&
        password.trimmed.count >= 6 &&
        agree
    }

    private var phoneDigits: String {
        phone.filter { $0.isNumber }
    }

    // MARK: - Submit
    private func submitRegistration() {
        guard isValid else { return }

        isSubmitting = true
        lastStatus = ""
        lastClinicId = nil

        let req = ClinicRegisterRequest(
            clinic_name: clinicName.trimmed,
            clinic_phone: phoneDigits,
            clinic_email: email.trimmed.lowercased(),
            address: address.trimmed,
            city: city.trimmed,
            state: state.trimmed,
            pincode: pincode.trimmed,
            password: password.trimmed
        )

        Task {
            do {
                let res = try await ClinicAPI.shared.registerClinic(req: req)

                await MainActor.run {
                    isSubmitting = false

                    lastStatus = res.status.lowercased()
                    lastClinicId = res.clinicId

                    if lastStatus == "success" {
                        alertMsg = "\(res.message)\n\nYour Clinic ID:\n\(res.clinicId ?? "-")"
                    } else {
                        alertMsg = res.message.isEmpty ? "Clinic already exists" : res.message
                    }

                    showAlert = true
                }

            } catch {
                await MainActor.run {
                    isSubmitting = false
                    lastStatus = "fail"
                    alertMsg = "Error: \(error.localizedDescription)"
                    showAlert = true
                }
            }
        }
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

// MARK: - Helpers
private extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}

// MARK: - API Models
struct ClinicRegisterRequest: Codable {
    let clinic_name: String
    let clinic_phone: String
    let clinic_email: String
    let address: String
    let city: String
    let state: String
    let pincode: String
    let password: String
}

struct ClinicRegisterResponse: Codable {
    let status: String
    let message: String
    let clinicId: String?

    enum CodingKeys: String, CodingKey {
        case status, message
        case clinicId = "clinic_id"
    }
}
