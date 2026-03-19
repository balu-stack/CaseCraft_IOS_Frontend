import SwiftUI
import Foundation

struct AddDoctorView: View {

    // ✅ You must pass clinicId from clinic dashboard when opening this page
    let clinicId: String

    // MARK: - Input Fields
    @State private var doctorName = ""
    @State private var doctorPhone = ""
    @State private var email = ""
    @State private var specialization = ""

    // MARK: - Generated Credentials (from backend)
    @State private var generatedDoctorId: String? = nil
    @State private var generatedPassword: String? = nil

    @State private var isSubmitting = false

    @State private var showAlert = false
    @State private var alertMsg = ""

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {

                header
                formCard

                if let did = generatedDoctorId,
                   let pass = generatedPassword {
                    credentialsCard(doctorId: did, password: pass)
                }

                Color.clear.frame(height: 20)
            }
            .padding(.top, 12)
        }
        .navigationTitle("Add Doctor")
        .navigationBarTitleDisplayMode(.inline)
        .alert("CaseCraft", isPresented: $showAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(alertMsg)
        }
    }

    // MARK: - Header
    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: "stethoscope.circle.fill")
                .font(.system(size: 30))
                .symbolEffect(.pulse)

            VStack(alignment: .leading) {
                Text("Register Doctor")
                    .font(.title2).bold()
                Text("Add doctor to your clinic")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(.horizontal)
    }

    // MARK: - Form Card
    private var formCard: some View {
        VStack(spacing: 14) {

            inputField(title: "Doctor Name", text: $doctorName)
            inputField(title: "Phone Number", text: $doctorPhone, keyboard: .phonePad)
            inputField(title: "Email Address", text: $email, keyboard: .emailAddress)
            inputField(title: "Specialization", text: $specialization)

            Button(action: submitToBackend) {
                HStack(spacing: 10) {
                    if isSubmitting {
                        ProgressView()
                    } else {
                        Image(systemName: "person.badge.key.fill")
                    }
                    Text(isSubmitting ? "Generating..." : "Generate Doctor ID")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(.primary.opacity(0.3), lineWidth: 1)
                )
            }
            .disabled(!isValid || isSubmitting)
            .opacity((isValid && !isSubmitting) ? 1 : 0.5)
        }
        .padding()
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(.primary.opacity(0.15), lineWidth: 1)
        )
        .padding(.horizontal)
    }

    // MARK: - Credentials Card
    private func credentialsCard(doctorId: String, password: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {

            HStack {
                Text("Doctor Credentials")
                    .font(.headline)
                Spacer()
                Image(systemName: "checkmark.seal.fill")
                    .foregroundColor(.green)
            }

            Divider()

            credentialRow(title: "Doctor ID", value: doctorId)
            credentialRow(title: "Password", value: password)

            Button {
                UIPasteboard.general.string = "Doctor ID: \(doctorId)\nPassword: \(password)"
                alertMsg = "Credentials Copied"
                showAlert = true
            } label: {
                HStack {
                    Image(systemName: "doc.on.doc")
                    Text("Copy Credentials")
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(.primary.opacity(0.3))
                )
            }
            .padding(.top, 6)

        }
        .padding()
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(.primary.opacity(0.15))
        )
        .padding(.horizontal)
        .transition(.opacity.combined(with: .move(edge: .bottom)))
    }

    // MARK: - Helpers UI

    private func inputField(title: String,
                            text: Binding<String>,
                            keyboard: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.footnote)
                .foregroundStyle(.secondary)

            TextField(title, text: text)
                .keyboardType(keyboard)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
                .padding()
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(.primary.opacity(0.2))
                )
        }
    }

    private func credentialRow(title: String, value: String) -> some View {
        HStack {
            Text(title).foregroundStyle(.secondary)
            Spacer()
            Text(value).fontWeight(.semibold)
        }
    }

    // MARK: - Validation
    private var isValid: Bool {
        doctorName.trimmed.count > 2 &&
        doctorPhoneDigits.count >= 10 &&
        email.trimmed.contains("@") &&
        specialization.trimmed.count > 2
    }

    private var doctorPhoneDigits: String {
        doctorPhone.filter { $0.isNumber }
    }

    // MARK: - Backend Submit
    private func submitToBackend() {
        guard isValid else { return }

        isSubmitting = true
        generatedDoctorId = nil
        generatedPassword = nil

        let req = AddDoctorRequest(
            clinic_id: clinicId,
            doctor_name: doctorName.trimmed,
            doctor_email: email.trimmed.lowercased(),
            doctor_phone: doctorPhoneDigits,
            specialization: specialization.trimmed
        )

        Task {
            do {
                let res = try await ClinicDoctorAPI.shared.addDoctor(req: req)

                await MainActor.run {
                    isSubmitting = false

                    if res.status.lowercased() == "success" {
                        generatedDoctorId = res.doctor_id
                        generatedPassword = res.password
                        alertMsg = res.message
                    } else {
                        alertMsg = res.message.isEmpty ? "Doctor already exists" : res.message
                    }

                    showAlert = true
                }

            } catch {
                await MainActor.run {
                    isSubmitting = false
                    alertMsg = "Server error: \(error.localizedDescription)"
                    showAlert = true
                }
            }
        }
    }
}

private extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}

#Preview {
    NavigationStack {
        AddDoctorView(clinicId: "CABC9087A4F8")
    }
}

