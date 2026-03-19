import SwiftUI

struct ClinicDashboardView: View {

    @State private var totalDoctors = 0
    @State private var totalPatients = 0
    @State private var totalCases = 0
    @State private var completed = 0
    @State private var inProgress = 0

    @State private var isLoading = false

    private let grid = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    private var clinicId: String {
        ClinicSession.shared.clinicId
    }

    var body: some View {
        ZStack {

            CaseCraftBackground()

            ScrollView(showsIndicators: false) {

                VStack(spacing: 18) {

                    header

                    if isLoading {
                        ProgressView("Loading dashboard...")
                            .tint(.white)
                    }

                    LazyVGrid(columns: grid, spacing: 14) {

                        StatTile(
                            title: "Doctors",
                            value: "\(totalDoctors)",
                            icon: "stethoscope",
                            tint: .purple
                        )

                        StatTile(
                            title: "Patients",
                            value: "\(totalPatients)",
                            icon: "person.3.fill",
                            tint: .cyan
                        )

                        StatTile(
                            title: "Cases",
                            value: "\(totalCases)",
                            icon: "doc.text.fill",
                            tint: .blue
                        )

                        StatTile(
                            title: "Completed",
                            value: "\(completed)",
                            icon: "checkmark.seal.fill",
                            tint: .green
                        )

                        StatTile(
                            title: "In Progress",
                            value: "\(inProgress)",
                            icon: "square.and.pencil",
                            tint: .orange
                        )

                    }
                    .padding(.horizontal)

                    quickActions

                    Spacer(minLength: 20)
                }
                .padding(.top, 16)
            }
        }
        .navigationTitle("Clinic Home")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await loadDashboard()
        }
    }

    // MARK: HEADER

    private var header: some View {

        VStack(alignment: .leading, spacing: 6) {

            Text("Welcome Back")
                .font(.title2.bold())
                .foregroundStyle(.white)

            Text("Monitor your clinic activity and manage doctors & patients.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.85))
        }
        .padding(.horizontal)
    }

    // MARK: QUICK ACTIONS

    private var quickActions: some View {

        ClinicGlassCard {

            VStack(alignment: .leading, spacing: 12) {

                Text("Quick Actions")
                    .font(.headline)
                    .foregroundStyle(.white)

                NavigationLink {
                    GeneratePatientIDView()
                } label: {
                    ClinicActionRow(
                        icon: "person.badge.plus",
                        title: "Generate Patient ID",
                        subtitle: "Create patient profile"
                    )
                }
                .buttonStyle(.plain)

                NavigationLink {
                    ClinicCasesView()
                } label: {
                    ClinicActionRow(
                        icon: "doc.text.magnifyingglass",
                        title: "View Cases",
                        subtitle: "Review and manage cases"
                    )
                }
                .buttonStyle(.plain)

                NavigationLink {
                    AddDoctorView(clinicId: clinicId)
                } label: {
                    ClinicActionRow(
                        icon: "stethoscope",
                        title: "Add Doctor",
                        subtitle: "Create doctor login"
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal)
    }

    // MARK: LOAD DASHBOARD

    private func loadDashboard() async {

        isLoading = true

        guard let stats = await ClinicAPI.shared.fetchDashboardStats(clinicId: clinicId),
              stats.status == "success" else {

            isLoading = false
            return
        }

        totalDoctors = stats.total_doctors
        totalPatients = stats.total_patients
        totalCases = stats.total_cases
        completed = stats.completed
        inProgress = stats.in_progress

        isLoading = false
    }
}
