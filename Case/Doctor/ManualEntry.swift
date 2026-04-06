import SwiftUI

// MARK: - DATA MODEL (All form fields in one place)

final class CaseFormData: ObservableObject {

    // Page 1: Case History + Habits
    @Published var chiefComplaint = ""
    @Published var presentingIllness = ""
    @Published var pastMedicalHistory = ""
    @Published var medication = ""

    @Published var diet: DietType = .veg
    @Published var smoking: YesNo = .no
    @Published var panChewing: YesNo = .no
    @Published var gutkha: YesNo = .no
    @Published var thumbChewing: YesNo = .no
    @Published var tongueThrusting: YesNo = .no
    @Published var nailBiting: YesNo = .no
    @Published var lipBiting: YesNo = .no
    @Published var mouthBreathing: YesNo = .no

    // Page 2: Dental Status + Treatment/Notes
    @Published var treatmentSuggestions = ""
    @Published var treatmentNotes = ""
    @Published var dentalStatus: [String: String] = [:]

    // Page 3: Surgical / Extraction / WAR / Ortho
    @Published var surgicalContraindications = ""
    @Published var teethIndicatedForExtraction = ""
    @Published var impactedTeethWar = ""
    @Published var needForOrthognathicSurgery = ""
    @Published var typeOfOrthognathicCorrections = ""
    @Published var growthOrSwellingPresent = ""
    @Published var page3TreatmentSuggestions = ""
    @Published var page3Notes = ""

    // Page 4: Missing teeth / PDI
    @Published var missingTeeth = ""
    @Published var edentulousness = ""
    @Published var acpPdiClassification = ""
    @Published var abutmentAdjunctTherapy = ""
    @Published var abutmentInadequateToothStructure = ""
    @Published var occlusalEvaluation = ""
    @Published var classIVVariant = ""
    @Published var siebertsClassification = ""
    @Published var fullMouthRehabRequired = ""

    // Page 5: Ortho style fields
    @Published var headShape = ""
    @Published var faceShape = ""
    @Published var archShape = ""
    @Published var palatalVault = ""
    @Published var dentalMalocclusion = ""
    @Published var skeletalMalocclusion = ""
    @Published var chinProminence = ""
    @Published var nasolabialAngle = ""
    @Published var lipExamination = ""
    @Published var maxillaFeatures = ""
    @Published var mandibleFeatures = ""
    @Published var interarchRelation = ""
    @Published var individualToothVariations = ""

    // Page 6
    @Published var perioNotes = ""
    @Published var perioChart: [String: PerioMetrics] = [:]

    // Page 7
    @Published var facialForm = ""
    @Published var profileForm = ""
    @Published var salivaryGland = ""
    @Published var tmJoint = ""
    @Published var cervicalLymphNodes = ""
    @Published var others = ""

    @Published var lip = ""
    @Published var gingiva = ""
    @Published var alveolarMucosa = ""
    @Published var labialBuccalMucosa = ""
    @Published var tongue = ""
    @Published var floorOfMouth = ""
    @Published var palate = "Normal Class I"
    @Published var oroPharynx = ""

    @Published var labialFrenumUpper: FrenumClass = .classI
    @Published var labialFrenumLower: FrenumClass = .classI
    @Published var buccalFrenumUpperLeft: FrenumClass = .classI
    @Published var buccalFrenumUpperRight: FrenumClass = .classI
    @Published var buccalFrenumLowerLeft: FrenumClass = .classI
    @Published var buccalFrenumLowerRight: FrenumClass = .classI

    @Published var lingualFrenum = ""
}

// MARK: - Common Enums

enum YesNo: String, CaseIterable, Identifiable {
    case yes = "Yes"
    case no  = "No"
    var id: String { rawValue }
}

enum DietType: String, CaseIterable, Identifiable {
    case veg = "Veg"
    case nonVeg = "Non Veg"
    var id: String { rawValue }
}

enum FrenumClass: String, CaseIterable, Identifiable {
    case classI = "Class I"
    case classII = "Class II"
    case classIII = "Class III"
    var id: String { rawValue }
}

// MARK: - FLOW ROOT

enum EntryMode { case manual, speech }

// MARK: - MANUAL FLOW

struct ManualCaseFlowView: View {
    
    @StateObject private var form = CaseFormData()
    @State private var showMissingAlert = false
    @State private var missingFields: [String] = []
    @State private var goToReview = false
    @State private var autoSaveTask: Task<Void, Never>? = nil
    @State private var lastSavedAt: Date? = nil
    @State private var didLoadDraft = false
    @State private var enableAutoSave = false

    let patientId: String
    
    enum Page: Int, CaseIterable, Identifiable {
        case caseHistoryHabits
        case dentalStatus
        case surgical
        case missingTeethPdi
        case orthoAssessment
        case periodontal
        case softTissue
        
        var id: Int { rawValue }
        
        var title: String {
            switch self {
            case .caseHistoryHabits: return "Case History"
            case .dentalStatus: return "Dental Status"
            case .surgical: return "Surgical"
            case .missingTeethPdi: return "PDI / Missing Teeth"
            case .orthoAssessment: return "Ortho Assessment"
            case .periodontal: return "Periodontal"
            case .softTissue: return "Soft Tissue"
            }
        }
    }
    
    @State private var page: Page = .caseHistoryHabits
    
    var body: some View {
        VStack(spacing: 0) {
            progressHeader
            autoSaveBannerSection
            pageContent
            navBar
        }
        .environmentObject(form)
        .navigationTitle("Manual • \(page.title)")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            guard !didLoadDraft else { return }
            didLoadDraft = true
            await loadDraft()
            try? await Task.sleep(nanoseconds: 500_000_000)
            await MainActor.run { enableAutoSave = true }
        }
        .onChange(of: autoSaveTrigger) {
            guard enableAutoSave else { return }
            autoSaveDraft()
        }
        .onDisappear {
            autoSaveTask?.cancel()
        }
    }

    private var autoSaveBannerSection: some View {
        Group {
            if lastSavedAt != nil {
                autoSaveBanner
            }
        }
    }

    private var pageContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                currentPageView
                Spacer(minLength: 24)
            }
            .padding(16)
            .padding(.bottom, 20)
        }
    }

    @ViewBuilder
    private var currentPageView: some View {
        switch page {
        case .caseHistoryHabits:
            CaseHistoryHabitsPage()
        case .dentalStatus:
            DentalStatusPage()
        case .surgical:
            SurgicalContraindicationsPage()
        case .missingTeethPdi:
            MissingTeethPDIPage()
        case .orthoAssessment:
            OrthoAssessmentPage()
        case .periodontal:
            PeriodontalChartPage()
        case .softTissue:
            SoftTissueExamPage()
        }
    }

    private var autoSaveTrigger: String {
        [
            form.chiefComplaint,
            form.presentingIllness,
            form.pastMedicalHistory,
            form.medication,

            form.diet.rawValue,
            form.smoking.rawValue,
            form.panChewing.rawValue,
            form.gutkha.rawValue,
            form.thumbChewing.rawValue,
            form.tongueThrusting.rawValue,
            form.nailBiting.rawValue,
            form.lipBiting.rawValue,
            form.mouthBreathing.rawValue,

            form.treatmentSuggestions,
            form.treatmentNotes,
            String(describing: form.dentalStatus),

            form.surgicalContraindications,
            form.teethIndicatedForExtraction,
            form.impactedTeethWar,
            form.needForOrthognathicSurgery,
            form.typeOfOrthognathicCorrections,
            form.growthOrSwellingPresent,
            form.page3TreatmentSuggestions,
            form.page3Notes,

            form.missingTeeth,
            form.edentulousness,
            form.acpPdiClassification,
            form.abutmentAdjunctTherapy,
            form.abutmentInadequateToothStructure,
            form.occlusalEvaluation,
            form.classIVVariant,
            form.siebertsClassification,
            form.fullMouthRehabRequired,

            form.headShape,
            form.faceShape,
            form.archShape,
            form.palatalVault,
            form.dentalMalocclusion,
            form.skeletalMalocclusion,
            form.chinProminence,
            form.nasolabialAngle,
            form.lipExamination,
            form.maxillaFeatures,
            form.mandibleFeatures,
            form.interarchRelation,
            form.individualToothVariations,

            form.perioNotes,
            String(describing: form.perioChart),

            form.facialForm,
            form.profileForm,
            form.salivaryGland,
            form.tmJoint,
            form.cervicalLymphNodes,
            form.others,

            form.lip,
            form.gingiva,
            form.alveolarMucosa,
            form.labialBuccalMucosa,
            form.tongue,
            form.floorOfMouth,
            form.palate,
            form.oroPharynx,

            form.labialFrenumUpper.rawValue,
            form.labialFrenumLower.rawValue,
            form.buccalFrenumUpperLeft.rawValue,
            form.buccalFrenumUpperRight.rawValue,
            form.buccalFrenumLowerLeft.rawValue,
            form.buccalFrenumLowerRight.rawValue,

            form.lingualFrenum
        ].joined(separator: "|")
    }
    
    private var progressHeader: some View {
        let idx = page.rawValue + 1
        let total = Page.allCases.count

        return VStack(spacing: 8) {
            HStack {
                Text("Patient: \(patientId)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(idx)/\(total)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            
            ProgressView(value: Double(idx), total: Double(total))
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 10)
        .background(.thinMaterial)
    }

    private var autoSaveBanner: some View {
        HStack {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
            Text("Draft auto-saved")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.thinMaterial)
    }
    
    private var navBar: some View {
        HStack(spacing: 12) {
            Button {
                goBack()
            } label: {
                Text("Back")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.gray.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .disabled(page == .caseHistoryHabits)
            .opacity(page == .caseHistoryHabits ? 0.5 : 1)
            
            Button {
                nextOrFinish()
            } label: {
                Text(page == .softTissue ? "Finish" : "Next")
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
        .padding(16)
        .background(.thinMaterial)
        .alert("Missing Required Fields", isPresented: $showMissingAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(
                missingFields.isEmpty
                ? "Please fill required fields"
                : missingFields.joined(separator: "\n")
            )
        }
        .navigationDestination(isPresented: $goToReview) {
            ReviewDocumentView()
                .environmentObject(form)
        }
    }
    
    private func goBack() {
        guard let prev = Page(rawValue: page.rawValue - 1) else { return }
        page = prev
    }
    
    private func nextOrFinish() {

        Task {

            await saveDraftNow()   // 🔥 immediate save

            if page == .softTissue {

                missingFields = form.missingRequiredFields

                if missingFields.isEmpty {
                    goToReview = true
                } else {
                    showMissingAlert = true
                }

            } else {
                goNext()
            }
        }
    }
    
    private func goNext() {
        guard let next = Page(rawValue: page.rawValue + 1) else { return }
        page = next
    }

    private func autoSaveDraft() {
        let caseId = CaseSession.shared.caseId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !caseId.isEmpty else { return }

        autoSaveTask?.cancel()

        autoSaveTask = Task {
            try? await Task.sleep(nanoseconds: 2_000_000_000)

            if Task.isCancelled { return }

            let req = form.toSaveRequest(caseId: caseId, isFinalSubmit: false)

            do {
                _ = try await CaseFormAPI.shared.saveForm(req: req)
                await MainActor.run {
                    lastSavedAt = Date()
                }
            } catch {
                print("Auto-save failed: \(error.localizedDescription)")
            }
        }
    }
    private func saveDraftNow() async {

        let caseId = CaseSession.shared.caseId
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard !caseId.isEmpty else { return }

        let req = form.toSaveRequest(
            caseId: caseId,
            isFinalSubmit: false
        )

        do {
            _ = try await CaseFormAPI.shared.saveForm(req: req)

            await MainActor.run {
                lastSavedAt = Date()
            }

        } catch {
            print("Immediate save failed:", error.localizedDescription)
        }
    }
    private func loadDraft() async {

        let caseId = CaseSession.shared.caseId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !caseId.isEmpty else { return }

        do {

            let res = try await CaseFormLoadAPI.shared.loadForm(caseId: caseId)

            guard let data = res.form else { return }

            await MainActor.run {

                // Page 1
                form.chiefComplaint = data.chief_complaint ?? ""
                form.presentingIllness = data.presenting_illness ?? ""
                form.pastMedicalHistory = data.past_medical_history ?? ""
                form.medication = data.medication ?? ""

                form.diet = {
                    let v = (data.diet ?? "").lowercased()
                    if v.contains("non") { return .nonVeg }
                    return .veg
                }()

                func mapYesNo(_ value: String?) -> YesNo {
                    let v = (value ?? "").lowercased()
                    return v == "yes" ? .yes : .no
                }

                form.smoking = mapYesNo(data.smoking)
                form.panChewing = mapYesNo(data.pan_chewing)
                form.gutkha = mapYesNo(data.gutkha)
                form.thumbChewing = mapYesNo(data.thumb_chewing)
                form.tongueThrusting = mapYesNo(data.tongue_thrusting)
                form.nailBiting = mapYesNo(data.nail_biting)
                form.lipBiting = mapYesNo(data.lip_biting)
                form.mouthBreathing = mapYesNo(data.mouth_breathing)

                // Page 2
                form.treatmentSuggestions = data.treatment_suggestions ?? ""
                form.treatmentNotes = data.treatment_notes ?? ""
                if let dsStr = data.dental_status, let dsData = dsStr.data(using: .utf8) {
                    form.dentalStatus = (try? JSONDecoder().decode([String: String].self, from: dsData)) ?? [:]
                }

                // Page 3
                form.surgicalContraindications = data.surgical_contraindications ?? ""
                form.teethIndicatedForExtraction = data.teeth_indicated_for_extraction ?? ""
                form.impactedTeethWar = data.impacted_teeth_war ?? ""
                form.needForOrthognathicSurgery = data.need_for_orthognathic_surgery ?? ""
                form.typeOfOrthognathicCorrections = data.type_of_orthognathic_corrections ?? ""
                form.growthOrSwellingPresent = data.growth_or_swelling_present ?? ""
                form.page3TreatmentSuggestions = data.page3_treatment_suggestions ?? ""
                form.page3Notes = data.page3_notes ?? ""

                // Page 4
                form.missingTeeth = data.missing_teeth ?? ""
                form.edentulousness = data.edentulousness ?? ""
                form.acpPdiClassification = data.acp_pdi_classification ?? ""
                form.abutmentAdjunctTherapy = data.abutment_adjunct_therapy ?? ""
                form.abutmentInadequateToothStructure = data.abutment_inadequate_tooth_structure ?? ""
                form.occlusalEvaluation = data.occlusal_evaluation ?? ""
                form.classIVVariant = data.class_iv_variant ?? ""
                form.siebertsClassification = data.sieberts_classification ?? ""
                form.fullMouthRehabRequired = data.full_mouth_rehab_required ?? ""

                // Page 5
                form.headShape = data.head_shape ?? ""
                form.faceShape = data.face_shape ?? ""
                form.archShape = data.arch_shape ?? ""
                form.palatalVault = data.palatal_vault ?? ""
                form.dentalMalocclusion = data.dental_malocclusion ?? ""
                form.skeletalMalocclusion = data.skeletal_malocclusion ?? ""
                form.chinProminence = data.chin_prominence ?? ""
                form.nasolabialAngle = data.nasolabial_angle ?? ""
                form.lipExamination = data.lip_examination ?? ""
                form.maxillaFeatures = data.maxilla_features ?? ""
                form.mandibleFeatures = data.mandible_features ?? ""
                form.interarchRelation = data.interarch_relation ?? ""
                form.individualToothVariations = data.individual_tooth_variations ?? ""

                // Page 6
                form.perioNotes = data.perio_notes ?? ""
                if let psStr = data.perio_chart, let psData = psStr.data(using: .utf8) {
                    form.perioChart = (try? JSONDecoder().decode([String: PerioMetrics].self, from: psData)) ?? [:]
                }

                // Page 7
                form.facialForm = data.facial_form ?? ""
                form.profileForm = data.profile_form ?? ""
                form.salivaryGland = data.salivary_gland ?? ""
                form.tmJoint = data.tm_joint ?? ""
                form.cervicalLymphNodes = data.cervical_lymph_nodes ?? ""
                form.others = data.others ?? ""

                form.lip = data.lip ?? ""
                form.gingiva = data.gingiva ?? ""
                form.alveolarMucosa = data.alveolar_mucosa ?? ""
                form.labialBuccalMucosa = data.labial_buccal_mucosa ?? ""
                form.tongue = data.tongue ?? ""
                form.floorOfMouth = data.floor_of_mouth ?? ""
                form.palate = data.palate ?? ""
                form.oroPharynx = data.oro_pharynx ?? ""

                form.lingualFrenum = data.lingual_frenum ?? ""

                func mapFrenum(_ value: String?) -> FrenumClass {
                    let v = (value ?? "")
                        .lowercased()
                        .replacingOccurrences(of: " ", with: "")

                    switch v {
                    case "classi", "class1":
                        return .classI
                    case "classii", "class2":
                        return .classII
                    case "classiii", "class3":
                        return .classIII
                    default:
                        return .classI
                    }
                }

                form.labialFrenumUpper = mapFrenum(data.labial_frenum_upper)
                form.labialFrenumLower = mapFrenum(data.labial_frenum_lower)
                form.buccalFrenumUpperLeft = mapFrenum(data.buccal_frenum_upper_left)
                form.buccalFrenumUpperRight = mapFrenum(data.buccal_frenum_upper_right)
                form.buccalFrenumLowerLeft = mapFrenum(data.buccal_frenum_lower_left)
                form.buccalFrenumLowerRight = mapFrenum(data.buccal_frenum_lower_right)
            }

        } catch {
            print("Draft load failed:", error.localizedDescription)
        }
    }
}
extension CaseFormData {
    var missingRequiredFields: [String] {
        var missing: [String] = []

        func req(_ label: String, _ value: String) {
            if value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                missing.append(label)
            }
        }

        req("Chief Complaint", chiefComplaint)
        req("Presenting Illness", presentingIllness)
        req("Missing Teeth", missingTeeth)
        req("Head Shape", headShape)
        req("Face Shape", faceShape)

        return missing
    }

    var isComplete: Bool {
        missingRequiredFields.isEmpty
    }
}

struct PerioMetrics: Codable, Equatable {
    var fur: String = ""
    var mob: String = ""
    var bop: String = ""
    var cal: String = ""
    var pd: String = ""
}
