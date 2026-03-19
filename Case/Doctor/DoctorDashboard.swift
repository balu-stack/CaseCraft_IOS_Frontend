import SwiftUI

// MARK: - MODEL

struct CaseItem: Identifiable, Hashable {
    let id: String
    var caseId: String
    var patientId: String
    var title: String
    var date: String
    var status: CaseStatus
    var entryMode: String
}

enum CaseStatus: String, CaseIterable, Identifiable {
    case completed = "Completed"
    case pending = "Pending"
    case inDraft = "In Draft"
    case inProgress = "In Progress"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .completed: return "checkmark.seal.fill"
        case .pending: return "clock.fill"
        case .inDraft: return "square.and.pencil"
        case .inProgress: return "bolt.fill"
        }
    }

    var tint: Color {
        switch self {
        case .completed: return .green
        case .pending: return .orange
        case .inDraft: return .blue
        case .inProgress: return .purple
        }
    }

    init(apiStatus: String) {
        switch apiStatus.lowercased() {
        case "completed":
            self = .completed
        case "draft":
            self = .inDraft
        case "in_progress":
            self = .inProgress
        default:
            self = .pending
        }
    }
}

// MARK: - ROOT

struct DoctorDashboardRootView: View {
    @EnvironmentObject private var appState: AppState
    @State private var showStart = false
    @State private var selectedTab = 0

    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(red: 10/255, green: 32/255, blue: 66/255, alpha: 0.96)

        appearance.stackedLayoutAppearance.normal.iconColor = UIColor.white.withAlphaComponent(0.55)
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor.white.withAlphaComponent(0.55)
        ]

        appearance.stackedLayoutAppearance.selected.iconColor = UIColor.white
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor.white
        ]

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {

                TabView(selection: $selectedTab) {

                    HomeView()
                        .environmentObject(appState)
                        .tabItem {
                            Label("Home", systemImage: "house.fill")
                        }
                        .tag(0)

                    AllCasesView()
                        .environmentObject(appState)
                        .tabItem {
                            Label("Cases", systemImage: "folder.fill")
                        }
                        .tag(1)

                    ProfileView()
                        .environmentObject(appState)
                        .tabItem {
                            Label("Profile", systemImage: "person.crop.circle.fill")
                        }
                        .tag(2)
                }

                if selectedTab == 0 {
                    Button {
                        showStart = true
                    } label: {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 86/255, green: 196/255, blue: 255/255),
                                            Color(red: 45/255, green: 113/255, blue: 255/255)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 68, height: 68)
                                .shadow(color: .blue.opacity(0.28), radius: 14, x: 0, y: 8)

                            Image(systemName: "plus")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundStyle(.white)
                        }
                    }
                    .padding(.trailing, 22)
                    .padding(.bottom, 84)
                }
            }
            .navigationDestination(isPresented: $showStart) {
                StartDocumentationView()
                    .environmentObject(appState)
            }
        }
    }
}

// MARK: - HOME

struct HomeView: View {
    @EnvironmentObject private var appState: AppState

    @State private var recent: [CaseItem] = []
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var animateTip = false
    @StateObject private var caseForm = CaseFormData()

    private let floatingMessages = [
        "3 active records need follow-up",
        "Review today’s completed documentation",
        "Speech entry works best on real device",
        "Keep drafts updated before final submit"
    ]
    @State private var currentMessageIndex = 0

    private var totalCompleted: Int { recent.filter { $0.status == .completed }.count }
    private var totalPending: Int { recent.filter { $0.status == .pending || $0.status == .inProgress || $0.status == .inDraft }.count }
    private var totalCases: Int { recent.count }

    var body: some View {
        ZStack {
            hospitalBackground

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    compactHeader
                    floatingInsightCard
                    statsGrid
                    recentCasesSection
                    Spacer(minLength: 110)
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 24)
            }
        }
        .navigationTitle("Home")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await loadCases()
            startFloatingMessages()
        }
        .refreshable {
            await loadCases()
        }
    }

    private var hospitalBackground: some View {
        LinearGradient(
            colors: [
                Color(red: 6/255, green: 26/255, blue: 56/255),
                Color(red: 9/255, green: 56/255, blue: 96/255),
                Color(red: 18/255, green: 96/255, blue: 124/255)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay(
            ZStack {
                Circle()
                    .fill(Color.cyan.opacity(0.10))
                    .frame(width: 220, height: 220)
                    .blur(radius: 60)
                    .offset(x: -120, y: -220)

                Circle()
                    .fill(Color.white.opacity(0.06))
                    .frame(width: 180, height: 180)
                    .blur(radius: 50)
                    .offset(x: 150, y: 260)

                RoundedRectangle(cornerRadius: 80)
                    .fill(Color.blue.opacity(0.06))
                    .frame(width: 260, height: 260)
                    .blur(radius: 60)
                    .offset(x: 120, y: -180)
            }
        )
        .ignoresSafeArea()
    }

    private var compactHeader: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("CaseCraft")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.72))

                Text("Doctor Workspace")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text(appState.doctorId.isEmpty ? "Hospital records dashboard" : appState.doctorId)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.68))
            }

            Spacer()

            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(.white.opacity(0.12))
                    .frame(width: 56, height: 56)

                Image(systemName: "cross.case.fill")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
            }
        }
    }

    private var floatingInsightCard: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.cyan.opacity(0.95), Color.blue.opacity(0.75)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 42, height: 42)

                Image(systemName: "sparkles")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("Doctor Tip")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.70))

                Text(floatingMessages[currentMessageIndex])
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(2)
            }

            Spacer()
        }
        .padding(14)
        .background(.white.opacity(0.10))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(.white.opacity(0.12), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .offset(y: animateTip ? -4 : 4)
        .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: animateTip)
        .onAppear {
            animateTip = true
        }
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            StatCard(title: "Total Cases", value: "\(totalCases)", icon: "doc.text.fill", tint: .cyan)
            StatCard(title: "Completed", value: "\(totalCompleted)", icon: "checkmark.seal.fill", tint: .green)
            StatCard(title: "Pending", value: "\(totalPending)", icon: "clock.fill", tint: .orange)
            StatCard(
                title: "In Draft",
                value: "\(recent.filter { $0.status == .inDraft }.count)",
                icon: "square.and.pencil",
                tint: .blue
            )
        }
    }

    private var recentCasesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Recent Cases")
                    .font(.title3.bold())
                    .foregroundStyle(.white)

                Text("Latest patient documentation records")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.68))
            }

            if isLoading {
                VStack(spacing: 12) {
                    ProgressView()
                        .tint(.white)

                    Text("Loading recent cases...")
                        .foregroundStyle(.white.opacity(0.72))
                        .font(.subheadline)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 12)

            } else if !errorMessage.isEmpty {
                Text(errorMessage)
                    .foregroundStyle(.red)
                    .font(.subheadline)

            } else if recent.isEmpty {
                Text("No cases found.")
                    .foregroundStyle(.white.opacity(0.72))
                    .font(.subheadline)
                    .padding(.top, 6)

            } else {
                VStack(spacing: 12) {
                    ForEach(Array(recent.prefix(5))) { item in
                        NavigationLink {
                            destinationView(for: item)
                        } label: {
                            CaseRow(item: item)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func destinationView(for item: CaseItem) -> some View {

        CaseSession.shared.caseId = item.caseId
        CaseSession.shared.patientId = item.patientId

        let mode = item.entryMode
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        if item.status == .completed {
            return AnyView(
                CaseReportView(item: item)
            )
        }

        if mode == "speech" {
            return AnyView(
                SpeechCaseFlowView(patientId: item.patientId)
                    .environmentObject(caseForm)
            )
        }

        return AnyView(
            ManualCaseFlowView(patientId: item.patientId)
                .environmentObject(caseForm)
        )
    }

    private func startFloatingMessages() {
        Timer.scheduledTimer(withTimeInterval: 3.2, repeats: true) { _ in
            withAnimation(.easeInOut(duration: 0.35)) {
                currentMessageIndex = (currentMessageIndex + 1) % floatingMessages.count
            }
        }
    }

    private func loadCases() async {
        let did = appState.doctorId.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard !did.isEmpty else { return }

        await MainActor.run {
            isLoading = true
            errorMessage = ""
        }

        do {
            let res = try await DoctorCasesAPI.shared.fetchCases(doctorId: did)

            let mapped = res.cases.map {
                CaseItem(
                    id: $0.case_id,
                    caseId: $0.case_id,
                    patientId: $0.patient_id,
                    title: $0.patient_name.isEmpty ? "Case Record" : $0.patient_name,
                    date: $0.date,
                    status: CaseStatus(apiStatus: $0.status),
                    entryMode: $0.entry_mode
                )
            }

            await MainActor.run {
                recent = mapped
                isLoading = false
            }
        } catch {
            await MainActor.run {
                errorMessage = "Failed to load cases"
                isLoading = false
            }
        }
    }
}

// MARK: - ALL CASES

struct AllCasesView: View {
    @EnvironmentObject private var appState: AppState

    @State private var allCases: [CaseItem] = []
    @State private var query = ""
    @State private var filter: CaseStatus? = nil
    @State private var isLoading = false
    @State private var errorMessage = ""
    @StateObject private var caseForm = CaseFormData()

    private var filtered: [CaseItem] {
        allCases.filter { item in
            let q = query.trimmingCharacters(in: .whitespacesAndNewlines)

            let matchesQuery =
                q.isEmpty ||
                item.patientId.lowercased().contains(q.lowercased()) ||
                item.title.lowercased().contains(q.lowercased()) ||
                item.caseId.lowercased().contains(q.lowercased())

            let matchesFilter = (filter == nil) || item.status == filter
            return matchesQuery && matchesFilter
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 6/255, green: 26/255, blue: 56/255),
                    Color(red: 9/255, green: 56/255, blue: 96/255),
                    Color(red: 18/255, green: 96/255, blue: 124/255)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    premiumSearchBar
                    premiumFilterBar

                    if isLoading {
                        VStack(spacing: 12) {
                            ProgressView()
                                .tint(.white)
                            Text("Loading cases...")
                                .foregroundStyle(.white.opacity(0.72))
                        }
                        .padding(.top, 20)

                    } else if !errorMessage.isEmpty {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                            .padding(.top, 20)

                    } else if filtered.isEmpty {
                        Text("No cases found.")
                            .foregroundStyle(.white.opacity(0.72))
                            .padding(.top, 20)

                    } else {
                        VStack(spacing: 12) {
                            ForEach(filtered) { item in
                                NavigationLink {
                                    destinationView(for: item)
                                } label: {
                                    CaseRow(item: item)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    Spacer(minLength: 24)
                }
                .padding(16)
                .padding(.bottom, 24)
            }
        }
        .navigationTitle("Cases")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await loadCases()
        }
        .refreshable {
            await loadCases()
        }
    }

    private func destinationView(for item: CaseItem) -> some View {
        CaseSession.shared.caseId = item.caseId
        CaseSession.shared.patientId = item.patientId

        let mode = item.entryMode.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        if item.status == .completed {
            return AnyView(
                CaseReportView(item: item)
            )
        }

        if mode == "speech" {
            return AnyView(
                SpeechCaseFlowView(patientId: item.patientId)
                    .environmentObject(caseForm)
            )
        }

        return AnyView(
            ManualCaseFlowView(patientId: item.patientId)
                .environmentObject(caseForm)
        )
    }

    private var premiumSearchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.white.opacity(0.72))

            TextField("Search by Patient ID / Name / Case ID", text: $query)
                .foregroundStyle(.white)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.white.opacity(0.72))
                }
            }
        }
        .padding(14)
        .background(.white.opacity(0.10))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(.white.opacity(0.12), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var premiumFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                premiumFilterChip(title: "All", isSelected: filter == nil) {
                    filter = nil
                }

                ForEach(CaseStatus.allCases) { st in
                    premiumFilterChip(title: st.rawValue, isSelected: filter == st) {
                        filter = st
                    }
                }
            }
            .padding(.horizontal, 2)
        }
    }

    private func premiumFilterChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(isSelected ? Color.white.opacity(0.20) : Color.white.opacity(0.08))
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(.white.opacity(isSelected ? 0.20 : 0.10), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }

    private func loadCases() async {
        let did = appState.doctorId.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard !did.isEmpty else { return }

        await MainActor.run {
            isLoading = true
            errorMessage = ""
        }

        do {
            let res = try await DoctorCasesAPI.shared.fetchCases(doctorId: did)

            let mapped = res.cases.map {
                CaseItem(
                    id: $0.case_id,
                    caseId: $0.case_id,
                    patientId: $0.patient_id,
                    title: $0.patient_name.isEmpty ? "Case Record" : $0.patient_name,
                    date: $0.date,
                    status: CaseStatus(apiStatus: $0.status),
                    entryMode: $0.entry_mode
                )
            }

            await MainActor.run {
                allCases = mapped
                isLoading = false
            }
        } catch {
            await MainActor.run {
                errorMessage = "Failed to load cases"
                isLoading = false
            }
        }
    }
}

// MARK: - REUSABLE UI

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    tint.opacity(0.92),
                                    tint.opacity(0.55)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 40, height: 40)
                        .shadow(color: tint.opacity(0.30), radius: 10, x: 0, y: 6)

                    Image(systemName: icon)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.white)
                }

                Spacer()
            }

            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white.opacity(0.72))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.white.opacity(0.10))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(.white.opacity(0.12), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

struct CaseRow: View {
    let item: CaseItem

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                item.status.tint.opacity(0.95),
                                item.status.tint.opacity(0.55)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 52, height: 52)
                    .shadow(color: item.status.tint.opacity(0.28), radius: 12, x: 0, y: 6)

                Image(systemName: item.status.icon)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(item.title)
                    .font(.headline)
                    .foregroundStyle(.white)

                Text(item.patientId)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white.opacity(0.76))

                Text("\(item.caseId) • \(item.date)")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.56))
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 8) {
                StatusPill(text: item.status.rawValue, tint: item.status.tint)

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white.opacity(0.42))
            }
        }
        .padding(14)
        .background(.white.opacity(0.10))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(.white.opacity(0.10), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

// MARK: - START DOCUMENTATION

struct StartDocumentationView: View {

    enum EntryMode: String, CaseIterable, Identifiable {
        case manual = "manual"
        case speech = "speech"
        var id: String { rawValue }
    }

    @EnvironmentObject private var appState: AppState
    

    @State private var patientId = ""
    @State private var isChecking = false
    @State private var showAlert = false
    @State private var alertMsg = ""

    @State private var patientVerified = false
    @State private var verifiedPatientName = ""

    @State private var showModePicker = false
    @State private var selectedMode: EntryMode = .manual

    @State private var goNext = false
    @StateObject private var caseForm = CaseFormData()

    var body: some View {
        ZStack {
            CaseCraftBackground()
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Verify Patient ID")
                            .font(.title2.bold())
                            .foregroundStyle(.white)

                        Text("Enter Patient ID to start documentation")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.72))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 8)

                    GlassPanel {
                        HStack(spacing: 10) {
                            Image(systemName: "person.text.rectangle")
                                .foregroundStyle(.white.opacity(0.72))

                            TextField("Patient ID", text: $patientId)
                                .foregroundStyle(.white)
                                .textInputAutocapitalization(.characters)
                                .autocorrectionDisabled()
                        }
                    }

                    Button {
                        Task { await verifyPatient() }
                    } label: {
                        HStack(spacing: 10) {
                            if isChecking {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Image(systemName: "checkmark.shield.fill")
                            }

                            Text(isChecking ? "Verifying..." : "Verify")
                                .fontWeight(.bold)

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.subheadline.weight(.semibold))
                        }
                        .foregroundStyle(.white)
                        .padding()
                        .background(
                            patientId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                            ? Color.white.opacity(0.08)
                            : Color.accentColor.opacity(0.32)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .disabled(patientId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isChecking)

                    if patientVerified {
                        GlassPanel {
                            HStack {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundStyle(.green)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Patient Verified")
                                        .fontWeight(.semibold)
                                        .foregroundStyle(.white)

                                    if !verifiedPatientName.isEmpty {
                                        Text(verifiedPatientName)
                                            .font(.subheadline)
                                            .foregroundStyle(.white.opacity(0.72))
                                    }
                                }

                                Spacer()

                                Text(patientId)
                                    .foregroundStyle(.white.opacity(0.72))
                            }
                        }
                    }

                    Spacer(minLength: 20)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
        }
        .navigationTitle("Start")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showModePicker) {
            ModePickerSheet(selectedMode: $selectedMode) {
                showModePicker = false
                Task { await startCase() }
            }
        }
        .navigationDestination(isPresented: $goNext) {
            DoctorCasePagesContainerView(
                patientId: patientId,
                mode: selectedMode == .manual ? .manual : .speech
            )
            .environmentObject(caseForm)
        }
        .alert("CaseCraft", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMsg)
        }
    }

    private func verifyPatient() async {
        let pid = patientId.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        let doctorId = appState.doctorId.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()

        guard !doctorId.isEmpty else {
            await MainActor.run {
                alertMsg = "Doctor ID missing. Please login again."
                showAlert = true
            }
            return
        }

        guard !pid.isEmpty else { return }

        await MainActor.run {
            isChecking = true
            patientVerified = false
            verifiedPatientName = ""
        }

        let req = VerifyPatientRequest(
            doctor_id: doctorId,
            patient_id: pid
        )

        do {
            let res = try await VerifyPatientAPI.shared.verifyPatient(req: req)

            await MainActor.run {
                isChecking = false

                if res.status.lowercased() == "success" {
                    patientId = pid
                    patientVerified = true
                    verifiedPatientName = res.patient_name ?? ""
                    showModePicker = true
                } else {
                    alertMsg = res.message ?? "Patient not found"
                    showAlert = true
                }
            }
        } catch {
            await MainActor.run {
                isChecking = false
                alertMsg = "Verification failed: \(error.localizedDescription)"
                showAlert = true
            }
        }
    }

    private func startCase() async {
        let doctorId = appState.doctorId.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        let pid = patientId.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()

        guard !doctorId.isEmpty else {
            await MainActor.run {
                alertMsg = "Doctor ID missing. Please login again."
                showAlert = true
            }
            return
        }

        guard !pid.isEmpty else {
            await MainActor.run {
                alertMsg = "Patient ID missing."
                showAlert = true
            }
            return
        }

        await MainActor.run {
            isChecking = true
        }

        let req = StartCaseRequest(
            doctor_id: doctorId,
            patient_id: pid,
            entry_mode: selectedMode.rawValue
        )

        do {
            let res = try await CaseStartAPI.shared.startCase(req: req)

            await MainActor.run {
                isChecking = false

                if res.status.lowercased() == "success", let caseId = res.case_id {
                    CaseSession.shared.caseId = caseId
                    CaseSession.shared.patientId = pid
                    goNext = true
                } else {
                    alertMsg = res.message
                    showAlert = true
                }
            }
        } catch {
            await MainActor.run {
                isChecking = false
                alertMsg = "Failed to start case: \(error.localizedDescription)"
                showAlert = true
            }
        }
    }
}

// MARK: - PROFILE

struct ProfileView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        ZStack {
            CaseCraftBackground()
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {

                    VStack(spacing: 10) {
                        Image(systemName: "person.crop.circle.fill")
                            .font(.system(size: 72))
                            .foregroundStyle(.white.opacity(0.9))

                        Text("Doctor Profile")
                            .font(.title2.bold())
                            .foregroundStyle(.white)

                        Text("Manage details & settings")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.72))
                    }
                    .padding(.top, 18)

                    GlassPanel {
                        ProfileRow(icon: "person.fill", title: "Name", value: appState.doctorName)
                        Divider().opacity(0.3)
                        ProfileRow(icon: "phone.fill", title: "Phone", value: appState.doctorPhone)
                        Divider().opacity(0.3)
                        ProfileRow(icon: "stethoscope", title: "Specialization", value: appState.specialization)
                    }

                    GlassPanel {
                        Button(role: .destructive) {
                            appState.screen = .landing
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                                Text("Logout")
                                Spacer()
                            }
                            .padding(.vertical, 6)
                            .foregroundStyle(.white)
                        }
                        .buttonStyle(.plain)
                    }

                    Spacer(minLength: 90)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
        }
        .navigationTitle("Profile")
    }
}

// MARK: - REUSABLE UI

struct GlassPanel<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) { content }
            .padding(14)
            .background(.white.opacity(0.10))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
            )
    }
}

struct ProfileRow: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .frame(width: 26)
                .foregroundStyle(.white.opacity(0.78))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.68))
                Text(value)
                    .font(.headline)
                    .foregroundStyle(.white)
            }

            Spacer()
        }
        .padding(.vertical, 4)
    }
}

// MARK: - OTHER SUPPORTING VIEWS

struct SpeechCaseStatusView: View {
    let patientId: String

    var body: some View {
        VStack(spacing: 12) {
            Text("Speech Flow")
                .font(.title2.bold())
            Text("Patient ID: \(patientId)")
                .foregroundStyle(.secondary)
            Text("Add your status list + speech recording here.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Spacer()
        }
        .padding()
        .navigationTitle("Speech")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct CaseDetailView: View {
    let item: CaseItem

    @StateObject private var form = CaseFormData()
    @State private var isLoading = true
    @State private var errorMessage = ""

    var body: some View {
        ScrollView {
            if isLoading {
                ProgressView()
                    .padding()
            } else if !errorMessage.isEmpty {
                Text(errorMessage)
                    .foregroundStyle(.red)
            } else {
                ReviewDocumentView()
                    .environmentObject(form)
            }
        }
        .navigationTitle(item.patientId)
        .task {
            await loadCase()
        }
    }

    private func loadCase() async {
        do {
            let res = try await CaseFormLoadAPI.shared.loadForm(caseId: item.caseId)

            if let data = res.form {
                await MainActor.run {
                    form.chiefComplaint = data.chief_complaint ?? ""
                    form.presentingIllness = data.presenting_illness ?? ""
                    form.pastMedicalHistory = data.past_medical_history ?? ""
                    form.medication = data.medication ?? ""

                    form.treatmentSuggestions = data.treatment_suggestions ?? ""
                    form.treatmentNotes = data.treatment_notes ?? ""

                    form.headShape = data.head_shape ?? ""
                    form.faceShape = data.face_shape ?? ""
                    form.archShape = data.arch_shape ?? ""
                    form.palatalVault = data.palatal_vault ?? ""

                    isLoading = false
                }
            }
        } catch {
            await MainActor.run {
                errorMessage = "Failed to load case"
                isLoading = false
            }
        }
    }
}

struct ModePickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedMode: StartDocumentationView.EntryMode
    var onContinue: () -> Void

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {

                Text("Choose Entry Mode")
                    .font(.title3.bold())
                    .frame(maxWidth: .infinity, alignment: .leading)

                VStack(spacing: 10) {
                    ForEach(StartDocumentationView.EntryMode.allCases) { m in
                        Button {
                            selectedMode = m
                        } label: {
                            HStack {
                                Image(systemName: m == .speech ? "mic.fill" : "square.and.pencil")
                                Text(m.rawValue)
                                    .fontWeight(.semibold)
                                Spacer()
                                if selectedMode == m {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(Color.accentColor)
                                }
                            }
                            .padding()
                            .background(.thinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }

                Button {
                    onContinue()
                } label: {
                    Text("Continue")
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }

                Spacer()
            }
            .padding(16)
            .navigationTitle("Mode")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

struct DoctorCasePagesContainerView: View {

    let patientId: String
    let mode: EntryMode

    @EnvironmentObject private var form: CaseFormData

    var body: some View {
        Group {
            if mode == .manual {
                ManualCaseFlowView(patientId: patientId)
            } else {
                SpeechCaseFlowView(patientId: patientId)
            }
        }
    }
}

struct StatusPill: View {
    let text: String
    let tint: Color

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(tint.opacity(0.16))
            .foregroundStyle(tint)
            .clipShape(Capsule())
            .overlay(
                Capsule().strokeBorder(tint.opacity(0.22), lineWidth: 1)
            )
    }
}

#Preview {
    DoctorDashboardRootView()
}
