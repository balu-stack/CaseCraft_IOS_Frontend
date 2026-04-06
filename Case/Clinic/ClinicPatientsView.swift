import SwiftUI

struct ClinicPatientsView: View {

    @State private var searchText = ""
    @State private var isLoading = false
    @State private var patients: [ClinicPatient] = []

    @State private var showAlert = false
    @State private var alertMsg = ""

    private var clinicId: String {
        ClinicSession.shared.clinicId
    }

    private var filtered: [ClinicPatient] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return patients }
        return patients.filter {
            $0.id.lowercased().contains(q) ||
            $0.name.lowercased().contains(q) ||
            $0.phone.lowercased().contains(q)
        }
    }

    var body: some View {
        ZStack {
            CaseCraftBackground()

            VStack(spacing: 12) {
                searchBar

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {

                        NavigationLink {
                            GeneratePatientIDView()
                        } label: {
                            ClinicActionRow(
                                icon: "person.badge.plus",
                                title: "Generate Patient ID",
                                subtitle: "Add new patient to your clinic"
                            )
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal)

                        ClinicGlassCard {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text("Patients")
                                        .font(.headline)
                                        .foregroundStyle(.white)

                                    Spacer()

                                    if isLoading {
                                        ProgressView().tint(.white)
                                    }
                                }

                                if filtered.isEmpty {
                                    Text(isLoading ? "Loading..." : "No patients found.")
                                        .foregroundStyle(.white.opacity(0.75))
                                        .font(.footnote)
                                } else {
                                    ForEach(filtered) { p in
                                        NavigationLink {
                                            ClinicPatientDetailView(patient: p)
                                        } label: {
                                            patientRow(p)
                                        }
                                        .buttonStyle(.plain)

                                        if p.id != filtered.last?.id {
                                            Divider().opacity(0.25)
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)

                        Spacer(minLength: 20)
                    }
                    .padding(.top, 6)
                    .padding(.bottom, 26)
                }
                .refreshable {
                    await loadPatients()
                }
            }
            .padding(.top, 10)
        }
        .navigationTitle("Patients")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await loadPatients()
        }
        .onAppear {
            Task { await loadPatients() }
        }
        .alert("CaseCraft", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMsg)
        }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.white.opacity(0.8))

            TextField("Search by ID / name / phone", text: $searchText)
                .foregroundStyle(.white)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            if !searchText.isEmpty {
                Button { searchText = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.white.opacity(0.8))
                }
            }
        }
        .padding(12)
        .background(.white.opacity(0.14))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(.white.opacity(0.18), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .padding(.horizontal)
    }

    private func patientRow(_ p: ClinicPatient) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "person.fill")
                .foregroundStyle(.white)
                .frame(width: 34, height: 34)
                .background(.white.opacity(0.14))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(p.name)
                    .font(.headline)
                    .foregroundStyle(.white)

                Text("ID: \(p.id)  •  \(p.phone)")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.75))

                if !p.city.isEmpty || !p.state.isEmpty {
                    Text("\(p.city)\(p.city.isEmpty || p.state.isEmpty ? "" : ", ")\(p.state)")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.65))
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundStyle(.white.opacity(0.6))
        }
        .padding(.vertical, 8)
    }

    @MainActor
    private func showMsg(_ text: String) {
        alertMsg = text
        showAlert = true
    }

    private func loadPatients() async {
        let cid = clinicId.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !cid.isEmpty else {
            await MainActor.run {
                showMsg("Clinic ID missing. Please login again.")
            }
            return
        }

        await MainActor.run { isLoading = true }

        do {
            let list = try await PatientAPI.shared.fetchPatients(clinicId: cid)
            await MainActor.run {
                patients = list
                isLoading = false
            }
        } catch {
            await MainActor.run {
                isLoading = false
                showMsg("Failed to load patients: \(error.localizedDescription)")
            }
        }
    }
}

struct ClinicPatientDetailView: View {
    let patient: ClinicPatient

    @Environment(\.dismiss) private var dismiss

    @State private var showDelete = false
    @State private var showAlert = false
    @State private var alertMsg = ""
    @State private var isDeleting = false
    @State private var deleteSuccess = false

    var body: some View {
        ZStack {
            CaseCraftBackground()

            VStack(spacing: 14) {
                ClinicGlassCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(patient.name)
                            .font(.title2.bold())
                            .foregroundStyle(.white)

                        Text("Patient ID: \(patient.id)")
                            .foregroundStyle(.white.opacity(0.75))

                        Text("Phone: \(patient.phone)")
                            .foregroundStyle(.white.opacity(0.75))

                        if !patient.city.isEmpty {
                            Text("City: \(patient.city)")
                                .foregroundStyle(.white.opacity(0.75))
                        }

                        if !patient.state.isEmpty {
                            Text("State: \(patient.state)")
                                .foregroundStyle(.white.opacity(0.75))
                        }

                        Button {
                            UIPasteboard.general.string = patient.id
                            alertMsg = "Patient ID copied"
                            showAlert = true
                        } label: {
                            Label("Copy Patient ID", systemImage: "doc.on.doc")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.black)
                                .padding(.vertical, 10)
                                .frame(maxWidth: .infinity)
                                .background(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .padding(.top, 8)
                    }
                }

                Button(role: .destructive) {
                    showDelete = true
                } label: {
                    HStack {
                        if isDeleting {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Image(systemName: "trash.fill")
                        }

                        Text(isDeleting ? "Deleting..." : "Delete Patient")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(.red.opacity(0.22))
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .disabled(isDeleting)

                Spacer()
            }
            .padding()
        }
        .navigationTitle("Patient")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog("Delete patient?", isPresented: $showDelete) {
            Button("Delete", role: .destructive) {
                deletePatient()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This will remove the patient from your clinic database.")
        }
        .alert("CaseCraft", isPresented: $showAlert) {
            Button("OK") {
                if deleteSuccess {
                    dismiss()
                }
            }
        } message: {
            Text(alertMsg)
        }
    }

    private func deletePatient() {
        isDeleting = true

        Task {
            do {
                let res = try await PatientAPI.shared.deletePatient(patientId: patient.id)

                await MainActor.run {
                    isDeleting = false
                    alertMsg = res.message
                    deleteSuccess = res.status.lowercased() == "success"
                    showAlert = true
                }
            } catch {
                await MainActor.run {
                    isDeleting = false
                    deleteSuccess = false
                    alertMsg = "Failed to delete patient: \(error.localizedDescription)"
                    showAlert = true
                }
            }
        }
    }
}
