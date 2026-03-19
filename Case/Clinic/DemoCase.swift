import SwiftUI

struct ClinicCaseItem: Identifiable, Hashable, Codable {
    let id: String
    let caseId: String
    let patientId: String
    let doctorId: String
    let status: String
    let updatedAt: String

    enum CodingKeys: String, CodingKey {
        case caseId = "case_id"
        case patientId = "patient_id"
        case doctorId = "doctor_id"
        case status
        case updatedAt = "updated_at"
    }

    init(caseId: String, patientId: String, doctorId: String, status: String, updatedAt: String) {
        self.id = caseId
        self.caseId = caseId
        self.patientId = patientId
        self.doctorId = doctorId
        self.status = status
        self.updatedAt = updatedAt
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)

        let caseId = try c.decode(String.self, forKey: .caseId)
        let patientId = (try? c.decode(String.self, forKey: .patientId)) ?? ""
        let doctorId = (try? c.decode(String.self, forKey: .doctorId)) ?? ""
        let status = (try? c.decode(String.self, forKey: .status)) ?? ""
        let updatedAt = (try? c.decode(String.self, forKey: .updatedAt)) ?? ""

        self.init(
            caseId: caseId,
            patientId: patientId,
            doctorId: doctorId,
            status: status,
            updatedAt: updatedAt
        )
    }
}

struct ClinicCasesListResponse: Codable {
    let status: String
    let message: String?
    let cases: [ClinicCaseItem]?
}

struct SimpleClinicResponse: Codable {
    let status: String
    let message: String
}

struct ClinicCasesView: View {

    @State private var searchText = ""
    @State private var selectedStatus: String = "All"
    private let statuses = ["All", "Completed", "Draft", "In Progress", "Pending"]

    @State private var cases: [ClinicCaseItem] = []
    @State private var isLoading = false

    @State private var showDeleteConfirm = false
    @State private var pendingDelete: ClinicCaseItem? = nil

    @State private var showAlert = false
    @State private var alertMsg = ""

    private var clinicId: String {
        ClinicSession.shared.clinicId
    }

    private var filtered: [ClinicCaseItem] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        return cases.filter { c in
            let normalizedStatus = displayStatus(c.status)
            let matchStatus = selectedStatus == "All" || normalizedStatus == selectedStatus

            let matchSearch =
                q.isEmpty ||
                c.caseId.lowercased().contains(q) ||
                c.patientId.lowercased().contains(q) ||
                c.doctorId.lowercased().contains(q)

            return matchStatus && matchSearch
        }
    }

    var body: some View {
        ZStack {
            CaseCraftBackground()

            VStack(spacing: 10) {
                searchBar
                statusChips

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {

                        if isLoading {
                            ClinicGlassCard {
                                VStack(spacing: 10) {
                                    ProgressView()
                                        .tint(.white)

                                    Text("Loading cases...")
                                        .font(.subheadline)
                                        .foregroundStyle(.white.opacity(0.8))
                                }
                                .frame(maxWidth: .infinity)
                            }
                            .padding(.horizontal)
                            .padding(.top, 8)

                        } else if filtered.isEmpty {
                            ClinicGlassCard {
                                VStack(spacing: 8) {
                                    Image(systemName: "doc.text.magnifyingglass")
                                        .font(.system(size: 36))
                                        .foregroundStyle(.white.opacity(0.75))

                                    Text("No cases found")
                                        .font(.headline)
                                        .foregroundStyle(.white)

                                    Text("Try changing filters or search.")
                                        .font(.footnote)
                                        .foregroundStyle(.white.opacity(0.75))
                                }
                                .frame(maxWidth: .infinity)
                            }
                            .padding(.horizontal)
                            .padding(.top, 8)

                        } else {
                            ForEach(filtered) { c in
                                NavigationLink {
                                    ClinicCaseDetailView(caseItem: c)
                                } label: {
                                    caseCard(c)
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button(role: .destructive) {
                                        pendingDelete = c
                                        showDeleteConfirm = true
                                    } label: {
                                        Label("Delete Case", systemImage: "trash.fill")
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }

                        Spacer(minLength: 20)
                    }
                    .padding(.top, 6)
                    .padding(.bottom, 26)
                }
                .refreshable {
                    await loadCases()
                }
            }
            .padding(.top, 10)
        }
        .navigationTitle("Cases")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog("Delete case?", isPresented: $showDeleteConfirm) {
            Button("Delete", role: .destructive) {
                if let del = pendingDelete {
                    deleteCase(del)
                }
            }
            Button("Cancel", role: .cancel) {
                pendingDelete = nil
            }
        } message: {
            Text("This will remove the case documentation permanently.")
        }
        .alert("CaseCraft", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMsg)
        }
        .task {
            await loadCases()
        }
        .onAppear {
            Task { await loadCases() }
        }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.white.opacity(0.8))

            TextField("Search Case/Patient/Doctor ID", text: $searchText)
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

    private var statusChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(statuses, id: \.self) { s in
                    Button {
                        selectedStatus = s
                    } label: {
                        Text(s)
                            .font(.footnote.weight(selectedStatus == s ? .semibold : .regular))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(selectedStatus == s ? .white.opacity(0.22) : .white.opacity(0.12))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 4)
        }
    }

    private func caseCard(_ c: ClinicCaseItem) -> some View {
        ClinicGlassCard {
            HStack(spacing: 12) {
                Image(systemName: "doc.text.fill")
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(.white.opacity(0.14))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 2) {
                    Text(c.caseId)
                        .font(.headline)
                        .foregroundStyle(.white)

                    Text("Patient: \(c.patientId)  •  Doctor: \(c.doctorId)")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.75))

                    Text("Updated: \(c.updatedAt)")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }

                Spacer()

                Text(displayStatus(c.status))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.white.opacity(0.18))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private func displayStatus(_ raw: String) -> String {
        switch raw.lowercased() {
        case "completed":
            return "Completed"
        case "draft":
            return "Draft"
        case "in_progress":
            return "In Progress"
        case "pending":
            return "Pending"
        default:
            return raw.isEmpty ? "Pending" : raw.capitalized
        }
    }

    @MainActor
    private func showError(_ msg: String) {
        alertMsg = msg
        showAlert = true
    }

    private func loadCases() async {
        let cid = clinicId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cid.isEmpty else {
            await MainActor.run {
                showError("Clinic ID missing. Please login again.")
            }
            return
        }

        await MainActor.run {
            isLoading = true
        }

        do {
            let list = try await ClinicCasesAPI.shared.fetchCases(clinicId: cid)
            await MainActor.run {
                cases = list
                isLoading = false
            }
        } catch {
            await MainActor.run {
                isLoading = false
                showError("Failed to load cases: \(error.localizedDescription)")
            }
        }
    }

    private func deleteCase(_ item: ClinicCaseItem) {
        Task {
            do {
                let res = try await ClinicCasesAPI.shared.deleteCase(caseId: item.caseId)

                await MainActor.run {
                    if res.status.lowercased() == "success" {
                        cases.removeAll { $0.caseId == item.caseId }
                    } else {
                        alertMsg = res.message
                        showAlert = true
                    }
                    pendingDelete = nil
                }
            } catch {
                await MainActor.run {
                    alertMsg = "Failed to delete case: \(error.localizedDescription)"
                    showAlert = true
                    pendingDelete = nil
                }
            }
        }
    }
}
