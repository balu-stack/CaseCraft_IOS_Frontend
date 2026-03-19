import SwiftUI

struct ClinicDoctorsView: View {

    @State private var searchText = ""

    @State private var isLoading = false
    @State private var doctors: [Doctor] = []

    @State private var showAlert = false
    @State private var alertMsg = ""

    private var clinicId: String {
        ClinicSession.shared.clinicId
    }

    private var filtered: [Doctor] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return doctors }
        return doctors.filter {
            $0.id.lowercased().contains(q) ||
            $0.name.lowercased().contains(q) ||
            $0.phone.lowercased().contains(q) ||
            $0.specialization.lowercased().contains(q)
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
                            // ✅ pass clinic_id to AddDoctorView
                            AddDoctorView(clinicId: clinicId)
                        } label: {
                            ClinicActionRow(
                                icon: "stethoscope",
                                title: "Add Doctor",
                                subtitle: "Generate Doctor ID & Password"
                            )
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal)

                        ClinicGlassCard {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text("Doctors")
                                        .font(.headline)
                                        .foregroundStyle(.white)

                                    Spacer()

                                    if isLoading {
                                        ProgressView().tint(.white)
                                    }
                                }

                                if filtered.isEmpty {
                                    Text(isLoading ? "Loading..." : "No doctors found.")
                                        .font(.footnote)
                                        .foregroundStyle(.white.opacity(0.75))
                                } else {
                                    ForEach(filtered) { d in
                                        NavigationLink {
                                            DoctorDetailView(doctor: d)
                                        } label: {
                                            doctorRow(d)
                                        }
                                        .buttonStyle(.plain)

                                        if d.id != filtered.last?.id { Divider().opacity(0.25) }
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
                .refreshable { await loadDoctors() }
            }
            .padding(.top, 10)
        }
        .navigationTitle("Doctors")
        .navigationBarTitleDisplayMode(.inline)
        .alert("CaseCraft", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMsg)
        }
        .task {
            await loadDoctors()
        }
    }

    // MARK: UI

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
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.18), lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }

    private func doctorRow(_ d: Doctor) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "stethoscope")
                .foregroundStyle(.white)
                .frame(width: 34, height: 34)
                .background(.white.opacity(0.14))
                .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 2) {
                Text(d.name).font(.headline).foregroundStyle(.white)
                Text("ID: \(d.id) • \(d.specialization)")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.75))
                Text("Phone: \(d.phone)")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.70))
            }

            Spacer()

            Text(d.active ? "Active" : "Inactive")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background((d.active ? Color.green : Color.orange).opacity(0.22))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .padding(.vertical, 8)
    }

    // MARK: Data

    @MainActor
    private func showError(_ msg: String) {
        alertMsg = msg
        showAlert = true
    }

    private func loadDoctors() async {
        let cid = clinicId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cid.isEmpty else {
            await MainActor.run { showError("Clinic ID missing. Please login again.") }
            return
        }

        await MainActor.run { isLoading = true }
        do {
            let list = try await ClinicDoctorAPI.shared.fetchDoctors(clinicId: cid)
            await MainActor.run {
                doctors = list
                isLoading = false
            }
        } catch {
            await MainActor.run {
                isLoading = false
                showError("Failed to load doctors: \(error.localizedDescription)")
            }
        }
    }
}

// MARK: - Doctor Detail

import SwiftUI

struct DoctorDetailView: View {
    let doctor: Doctor

    @Environment(\.dismiss) private var dismiss

    @State private var showDelete = false
    @State private var isDeleting = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var deleteSuccess = false

    var body: some View {
        ZStack {
            CaseCraftBackground()

            VStack(spacing: 14) {
                ClinicGlassCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(doctor.name)
                            .font(.title2.bold())
                            .foregroundStyle(.white)

                        Text("Doctor ID: \(doctor.id)")
                            .foregroundStyle(.white.opacity(0.75))

                        Text("Specialization: \(doctor.specialization)")
                            .foregroundStyle(.white.opacity(0.75))

                        Text("Phone: \(doctor.phone)")
                            .foregroundStyle(.white.opacity(0.75))

                        Text("Status: \(doctor.active ? "Active" : "Inactive")")
                            .foregroundStyle(.white.opacity(0.75))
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

                        Text(isDeleting ? "Deleting..." : "Delete Doctor")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(.red.opacity(0.22))
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .disabled(isDeleting)

                Spacer()
            }
            .padding()
        }
        .navigationTitle("Doctor")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog("Delete doctor?", isPresented: $showDelete) {
            Button("Delete", role: .destructive) {
                deleteDoctor()
            }

            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This will remove the doctor from your clinic database.")
        }
        .alert("CaseCraft", isPresented: $showAlert) {
            Button("OK") {
                if deleteSuccess {
                    dismiss()
                }
            }
        } message: {
            Text(alertMessage)
        }
    }

    private func deleteDoctor() {
        isDeleting = true

        Task {
            do {
                let res = try await ClinicDoctorAPI.shared.deleteDoctor(doctorId: doctor.id)

                await MainActor.run {
                    isDeleting = false
                    alertMessage = res.message
                    deleteSuccess = res.status.lowercased() == "success"
                    showAlert = true
                }
            } catch {
                await MainActor.run {
                    isDeleting = false
                    alertMessage = "Failed to delete doctor: \(error.localizedDescription)"
                    deleteSuccess = false
                    showAlert = true
                }
            }
        }
    }
}
