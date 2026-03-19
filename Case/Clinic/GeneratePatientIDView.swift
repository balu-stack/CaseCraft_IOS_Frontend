import SwiftUI

struct GeneratePatientIDView: View {

    @State private var name = ""
    @State private var phone = ""
    @State private var city = ""
    @State private var state = ""

    @State private var isSaving = false
    @State private var createdId: String? = nil
    @State private var showAlert = false
    @State private var alertMsg = ""

    private var clinicId: String {
        ClinicSession.shared.clinicId
    }

    var body: some View {
        ZStack {
            CaseCraftBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {

                    ClinicGlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("New Patient")
                                .font(.headline)
                                .foregroundStyle(.white)

                            field("Patient Name", text: $name, keyboard: .default)
                                .textInputAutocapitalization(.words)

                            field("Phone Number", text: $phone, keyboard: .phonePad)

                            field("City", text: $city, keyboard: .default)
                                .textInputAutocapitalization(.words)

                            field("State", text: $state, keyboard: .default)
                                .textInputAutocapitalization(.words)
                        }
                    }

                    if let id = createdId {
                        ClinicGlassCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Generated Patient ID")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.75))

                                HStack {
                                    Text(id)
                                        .font(.title3.bold())
                                        .foregroundStyle(.white)

                                    Spacer()

                                    Button {
                                        UIPasteboard.general.string = id
                                        alertMsg = "Patient ID copied"
                                        showAlert = true
                                    } label: {
                                        Image(systemName: "doc.on.doc")
                                            .foregroundStyle(.white)
                                            .padding(10)
                                            .background(.white.opacity(0.14))
                                            .clipShape(RoundedRectangle(cornerRadius: 12))
                                    }
                                }
                            }
                        }
                    }

                    Button {
                        createPatient()
                    } label: {
                        HStack(spacing: 10) {
                            if isSaving {
                                ProgressView().tint(.black)
                            } else {
                                Image(systemName: "checkmark.seal.fill")
                            }

                            Text(isSaving ? "Saving..." : "Save & Generate ID")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(.white)
                        .foregroundStyle(.black)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(color: .black.opacity(0.18), radius: 18, x: 0, y: 10)
                    }
                    .disabled(!canSave || isSaving)
                    .opacity(!canSave ? 0.75 : 1)

                    Spacer(minLength: 20)
                }
                .padding()
            }
        }
        .navigationTitle("Generate Patient ID")
        .navigationBarTitleDisplayMode(.inline)
        .alert("CaseCraft", isPresented: $showAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(alertMsg)
        }
    }

    private var canSave: Bool {
        !name.trimmed.isEmpty &&
        !phoneDigits.isEmpty
    }

    private var phoneDigits: String {
        phone.filter { $0.isNumber }
    }

    @ViewBuilder
    private func field(_ placeholder: String,
                       text: Binding<String>,
                       keyboard: UIKeyboardType) -> some View {
        TextField(placeholder, text: text)
            .keyboardType(keyboard)
            .padding(12)
            .background(.white.opacity(0.14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(.white.opacity(0.18), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .foregroundStyle(.white)
            .autocorrectionDisabled(true)
    }

    private func createPatient() {
        let cid = clinicId.trimmed
        guard !cid.isEmpty else {
            alertMsg = "Clinic ID missing. Please login again."
            showAlert = true
            return
        }

        guard canSave else { return }

        isSaving = true
        createdId = nil

        let req = CreatePatientRequest(
            clinic_id: cid,
            patient_name: name.trimmed,
            phone_number: phoneDigits,
            city: city.trimmed.isEmpty ? nil : city.trimmed,
            state: state.trimmed.isEmpty ? nil : state.trimmed
        )

        Task {
            do {
                let res = try await PatientAPI.shared.createPatient(req: req)

                await MainActor.run {
                    isSaving = false
                    alertMsg = res.message

                    if res.status.lowercased() == "success" {
                        createdId = res.patient_id
                    }

                    showAlert = true
                }
            } catch {
                await MainActor.run {
                    isSaving = false
                    alertMsg = "Server error: \(error.localizedDescription)"
                    showAlert = true
                }
            }
        }
    }
}

private extension String {
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
