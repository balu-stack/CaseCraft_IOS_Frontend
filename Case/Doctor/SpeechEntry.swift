//
//  SpeechEntry.swift
//  Case
//
//  Created by SAIL L1 on 25/02/26.
//

import SwiftUI

struct SpeechCaseFlowView: View {

    let patientId: String
    @StateObject private var form = CaseFormData()
    @StateObject private var asr = SpeechRecognizer()

    enum SpeechPage: String, CaseIterable, Identifiable {
        case caseHistory = "Case History"
        case dentalStatus = "Dental Status"
        case surgical = "Surgical"
        case pdi = "PDI / Missing Teeth"
        case ortho = "Ortho Assessment"
        case perio = "Periodontal"
        case softTissue = "Soft Tissue"

        var id: String { rawValue }
    }

    @State private var selected: SpeechPage? = nil
    @State private var isParsing = false
    @State private var goToReview = false
    @State private var lastSavedAt: Date? = nil
    @State private var isSavingDraft = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {

                GlassPanel {
                    HStack {
                        Image(systemName: "mic.fill")
                        Text("Speech Mode")
                            .fontWeight(.bold)
                        Spacer()
                    }

                    Text("Patient: \(patientId)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                if isSavingDraft {
                    GlassPanel {
                        HStack {
                            ProgressView()
                            Text("Saving draft...")
                                .foregroundStyle(.secondary)
                            Spacer()
                        }
                    }
                } else if lastSavedAt != nil {
                    GlassPanel {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                            Text("Draft saved")
                                .foregroundStyle(.secondary)
                            Spacer()
                        }
                    }
                }

                Button {
                    Task {
                        if asr.isRecording {
                            await asr.stop()
                            await processSpeech()
                        } else {
                            await asr.start()
                        }
                    }
                } label: {
                    HStack {
                        Image(systemName: asr.isRecording ? "stop.circle.fill" : "waveform")
                        Text(buttonTitle)
                            .fontWeight(.bold)
                        Spacer()
                        if isParsing {
                            ProgressView()
                        } else {
                            Image(systemName: "chevron.right")
                        }
                    }
                    .padding()
                    .background(Color.accentColor.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
                .disabled(isParsing || isSavingDraft)

                GlassPanel {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Live Transcript")
                            .font(.headline)

                        Text(
                            asr.transcript.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                            ? "Speak now…"
                            : asr.transcript
                        )
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(.secondary)
                    }
                }

                if let err = asr.errorMessage {
                    GlassPanel {
                        Text(err)
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }

                VStack(spacing: 10) {
                    ForEach(SpeechPage.allCases) { p in
                        Button {
                            selected = p
                        } label: {
                            HStack {
                                Text(p.rawValue)
                                    .font(.headline)

                                Spacer()

                                let s = status(for: p)
                                StatusPill(text: s.text, tint: s.color)
                            }
                            .padding(14)
                            .background(.thinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }

                Button {
                    Task {
                        await saveDraftNow()
                        goToReview = true
                    }
                } label: {
                    HStack {
                        Image(systemName: "doc.text.fill")
                        Text("Review & Submit")
                            .fontWeight(.bold)
                        Spacer()
                        Image(systemName: "arrow.right")
                    }
                    .padding()
                    .background(Color.green.opacity(0.18))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
                .padding(.top, 6)

                Spacer(minLength: 20)
            }
            .padding(16)
        }
        .environmentObject(form)
        .navigationTitle("Speech")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await loadDraft()
        }
        .navigationDestination(item: $selected) { page in
            switch page {
            case .caseHistory:
                speechPageWrapper(title: page.rawValue) {
                    CaseHistoryHabitsPage()
                        .environmentObject(form)
                }

            case .dentalStatus:
                speechPageWrapper(title: page.rawValue) {
                    DentalStatusPage()
                        .environmentObject(form)
                }

            case .surgical:
                speechPageWrapper(title: page.rawValue) {
                    SurgicalContraindicationsPage()
                        .environmentObject(form)
                }

            case .pdi:
                speechPageWrapper(title: page.rawValue) {
                    MissingTeethPDIPage()
                        .environmentObject(form)
                }

            case .ortho:
                speechPageWrapper(title: page.rawValue) {
                    OrthoAssessmentPage()
                        .environmentObject(form)
                }

            case .perio:
                speechPageWrapper(title: page.rawValue) {
                    PeriodontalChartPage()
                        .environmentObject(form)
                }

            case .softTissue:
                speechPageWrapper(title: page.rawValue) {
                    SoftTissueExamPage()
                        .environmentObject(form)
                }
            }
        }
        .navigationDestination(isPresented: $goToReview) {
            ReviewDocumentView()
                .environmentObject(form)
        }
    }

    @ViewBuilder
    private func speechPageWrapper<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                content()
                Spacer(minLength: 24)
            }
            .padding(16)
            .padding(.bottom, 20)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var buttonTitle: String {
        if isParsing { return "Processing Speech..." }
        return asr.isRecording ? "Stop Recording" : "Start Recording"
    }

    private func status(for page: SpeechPage) -> (text: String, color: Color) {
        switch page {
        case .caseHistory:
            let filled = [
                form.chiefComplaint,
                form.presentingIllness,
                form.pastMedicalHistory,
                form.medication
            ].filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.count

            if filled >= 3 { return ("Completed", .green) }
            if filled > 0 { return ("Partial", .yellow) }
            return ("Pending", .orange)

        case .dentalStatus:
            let filled = [
                form.treatmentSuggestions,
                form.treatmentNotes
            ].filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.count

            if filled == 2 { return ("Completed", .green) }
            if filled > 0 { return ("Partial", .yellow) }
            return ("Pending", .orange)

        case .surgical:
            let filled = [
                form.surgicalContraindications,
                form.teethIndicatedForExtraction,
                form.impactedTeethWar,
                form.needForOrthognathicSurgery
            ].filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.count

            if filled >= 3 { return ("Completed", .green) }
            if filled > 0 { return ("Partial", .yellow) }
            return ("Pending", .orange)

        case .pdi:
            let filled = [
                form.missingTeeth,
                form.edentulousness,
                form.acpPdiClassification
            ].filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.count

            if filled >= 2 { return ("Completed", .green) }
            if filled > 0 { return ("Partial", .yellow) }
            return ("Pending", .orange)

        case .ortho:
            let filled = [
                form.headShape,
                form.faceShape,
                form.archShape,
                form.palatalVault
            ].filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.count

            if filled >= 3 { return ("Completed", .green) }
            if filled > 0 { return ("Partial", .yellow) }
            return ("Pending", .orange)

        case .perio:
            if !form.perioNotes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return ("Completed", .green)
            }
            return ("Pending", .orange)

        case .softTissue:
            let filled = [
                form.lip,
                form.gingiva,
                form.tongue,
                form.palate,
                form.oroPharynx
            ].filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.count

            if filled >= 3 { return ("Completed", .green) }
            if filled > 0 { return ("Partial", .yellow) }
            return ("Pending", .orange)
        }
    }

    private func processSpeech() async {
        let text = asr.transcript.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        await MainActor.run {
            isParsing = true
        }

        do {
            let result = try await SpeechParserAPI.shared.parseSpeech(text: text)

            await MainActor.run {
                assign(result.chief_complaint, to: &form.chiefComplaint)
                assign(result.presenting_illness, to: &form.presentingIllness)
                assign(result.past_medical_history, to: &form.pastMedicalHistory)
                assign(result.medication, to: &form.medication)

                assignDiet(result.diet)
                assignYesNo(result.smoking, to: &form.smoking)
                assignYesNo(result.pan_chewing, to: &form.panChewing)
                assignYesNo(result.gutkha, to: &form.gutkha)
                assignYesNo(result.thumb_chewing, to: &form.thumbChewing)
                assignYesNo(result.tongue_thrusting, to: &form.tongueThrusting)
                assignYesNo(result.nail_biting, to: &form.nailBiting)
                assignYesNo(result.lip_biting, to: &form.lipBiting)
                assignYesNo(result.mouth_breathing, to: &form.mouthBreathing)

                assign(result.treatment_suggestions, to: &form.treatmentSuggestions)
                assign(result.treatment_notes, to: &form.treatmentNotes)

                assign(result.surgical_contraindications, to: &form.surgicalContraindications)
                assign(result.teeth_indicated_for_extraction, to: &form.teethIndicatedForExtraction)
                assign(result.impacted_teeth_war, to: &form.impactedTeethWar)
                assign(result.need_for_orthognathic_surgery, to: &form.needForOrthognathicSurgery)
                assign(result.type_of_orthognathic_corrections, to: &form.typeOfOrthognathicCorrections)
                assign(result.growth_or_swelling_present, to: &form.growthOrSwellingPresent)
                assign(result.page3_treatment_suggestions, to: &form.page3TreatmentSuggestions)
                assign(result.page3_notes, to: &form.page3Notes)

                assign(result.missing_teeth, to: &form.missingTeeth)
                assign(result.edentulousness, to: &form.edentulousness)
                assign(result.acp_pdi_classification, to: &form.acpPdiClassification)
                assign(result.abutment_adjunct_therapy, to: &form.abutmentAdjunctTherapy)
                assign(result.abutment_inadequate_tooth_structure, to: &form.abutmentInadequateToothStructure)
                assign(result.occlusal_evaluation, to: &form.occlusalEvaluation)
                assign(result.class_iv_variant, to: &form.classIVVariant)
                assign(result.sieberts_classification, to: &form.siebertsClassification)
                assign(result.full_mouth_rehab_required, to: &form.fullMouthRehabRequired)

                assign(result.head_shape, to: &form.headShape)
                assign(result.face_shape, to: &form.faceShape)
                assign(result.arch_shape, to: &form.archShape)
                assign(result.palatal_vault, to: &form.palatalVault)
                assign(result.dental_malocclusion, to: &form.dentalMalocclusion)
                assign(result.skeletal_malocclusion, to: &form.skeletalMalocclusion)
                assign(result.chin_prominence, to: &form.chinProminence)
                assign(result.nasolabial_angle, to: &form.nasolabialAngle)
                assign(result.lip_examination, to: &form.lipExamination)
                assign(result.maxilla_features, to: &form.maxillaFeatures)
                assign(result.mandible_features, to: &form.mandibleFeatures)
                assign(result.interarch_relation, to: &form.interarchRelation)
                assign(result.individual_tooth_variations, to: &form.individualToothVariations)

                assign(result.perio_notes, to: &form.perioNotes)

                assign(result.facial_form, to: &form.facialForm)
                assign(result.profile_form, to: &form.profileForm)
                assign(result.salivary_gland, to: &form.salivaryGland)
                assign(result.tm_joint, to: &form.tmJoint)
                assign(result.cervical_lymph_nodes, to: &form.cervicalLymphNodes)
                assign(result.others, to: &form.others)

                assign(result.lip, to: &form.lip)
                assign(result.gingiva, to: &form.gingiva)
                assign(result.alveolar_mucosa, to: &form.alveolarMucosa)
                assign(result.labial_buccal_mucosa, to: &form.labialBuccalMucosa)
                assign(result.tongue, to: &form.tongue)
                assign(result.floor_of_mouth, to: &form.floorOfMouth)
                assign(result.palate, to: &form.palate)
                assign(result.oro_pharynx, to: &form.oroPharynx)

                assignFrenum(result.labial_frenum_upper, to: &form.labialFrenumUpper)
                assignFrenum(result.labial_frenum_lower, to: &form.labialFrenumLower)
                assignFrenum(result.buccal_frenum_upper_left, to: &form.buccalFrenumUpperLeft)
                assignFrenum(result.buccal_frenum_upper_right, to: &form.buccalFrenumUpperRight)
                assignFrenum(result.buccal_frenum_lower_left, to: &form.buccalFrenumLowerLeft)
                assignFrenum(result.buccal_frenum_lower_right, to: &form.buccalFrenumLowerRight)
                assign(result.lingual_frenum, to: &form.lingualFrenum)

                isParsing = false
            }

            await saveDraftNow()

        } catch {
            await MainActor.run {
                asr.errorMessage = "Speech parse failed: \(error.localizedDescription)"
                isParsing = false
            }
        }
    }

    private func saveDraftNow() async {
        let caseId = CaseSession.shared.caseId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !caseId.isEmpty else { return }

        await MainActor.run {
            isSavingDraft = true
        }

        let req = form.toSaveRequest(caseId: caseId, isFinalSubmit: false)

        do {
            _ = try await CaseFormAPI.shared.saveForm(req: req)

            await MainActor.run {
                lastSavedAt = Date()
                isSavingDraft = false
            }
        } catch {
            await MainActor.run {
                isSavingDraft = false
                asr.errorMessage = "Draft save failed: \(error.localizedDescription)"
            }
        }
    }

    private func loadDraft() async {
        let caseId = CaseSession.shared.caseId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !caseId.isEmpty else { return }

        do {
            let res = try await CaseFormLoadAPI.shared.loadForm(caseId: caseId)
            guard let data = res.form else { return }

            await MainActor.run {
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

                form.treatmentSuggestions = data.treatment_suggestions ?? ""
                form.treatmentNotes = data.treatment_notes ?? ""
                if let dsStr = data.dental_status, let dsData = dsStr.data(using: .utf8) {
                    form.dentalStatus = (try? JSONDecoder().decode([String: String].self, from: dsData)) ?? [:]
                }

                form.surgicalContraindications = data.surgical_contraindications ?? ""
                form.teethIndicatedForExtraction = data.teeth_indicated_for_extraction ?? ""
                form.impactedTeethWar = data.impacted_teeth_war ?? ""
                form.needForOrthognathicSurgery = data.need_for_orthognathic_surgery ?? ""
                form.typeOfOrthognathicCorrections = data.type_of_orthognathic_corrections ?? ""
                form.growthOrSwellingPresent = data.growth_or_swelling_present ?? ""
                form.page3TreatmentSuggestions = data.page3_treatment_suggestions ?? ""
                form.page3Notes = data.page3_notes ?? ""

                form.missingTeeth = data.missing_teeth ?? ""
                form.edentulousness = data.edentulousness ?? ""
                form.acpPdiClassification = data.acp_pdi_classification ?? ""
                form.abutmentAdjunctTherapy = data.abutment_adjunct_therapy ?? ""
                form.abutmentInadequateToothStructure = data.abutment_inadequate_tooth_structure ?? ""
                form.occlusalEvaluation = data.occlusal_evaluation ?? ""
                form.classIVVariant = data.class_iv_variant ?? ""
                form.siebertsClassification = data.sieberts_classification ?? ""
                form.fullMouthRehabRequired = data.full_mouth_rehab_required ?? ""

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

                form.perioNotes = data.perio_notes ?? ""
                if let psStr = data.perio_chart, let psData = psStr.data(using: .utf8) {
                    form.perioChart = (try? JSONDecoder().decode([String: PerioMetrics].self, from: psData)) ?? [:]
                }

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
            print("Speech draft load failed:", error.localizedDescription)
        }
    }

    private func assign(_ value: String?, to field: inout String) {
        let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !trimmed.isEmpty {
            field = trimmed
        }
    }

    private func assignDiet(_ value: String?) {
        let v = value?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""
        if v == "veg" {
            form.diet = .veg
        } else if v == "nonveg" || v == "non-veg" || v == "non veg" {
            form.diet = .nonVeg
        }
    }

    private func assignYesNo(_ value: String?, to field: inout YesNo) {
        let v = value?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""
        if v == "yes" {
            field = .yes
        } else if v == "no" {
            field = .no
        }
    }

    private func assignFrenum(_ value: String?, to field: inout FrenumClass) {
        let v = value?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""

        switch v {
        case "classi", "class1", "class i":
            field = .classI
        case "classii", "class2", "class ii":
            field = .classII
        case "classiii", "class3", "class iii":
            field = .classIII
        default:
            break
        }
    }
}


// MARK: - PAGE 1 (Case History + Habits)

struct CaseHistoryHabitsPage: View {

    @EnvironmentObject private var form: CaseFormData

    var body: some View {
        VStack(spacing: 12) {

            GlassPanel {
                Text("Medical Alert / Case History")
                    .font(.headline)

                LabeledTextEditor("Chief Complaint", text: $form.chiefComplaint, height: 90)
                LabeledTextEditor("History of Presenting Illness", text: $form.presentingIllness, height: 90)
                LabeledTextEditor("Past Medical History", text: $form.pastMedicalHistory, height: 70)
                LabeledTextEditor("Medication", text: $form.medication, height: 70)
            }

            GlassPanel {
                Text("Habits")
                    .font(.headline)

                    HStack {
                        Text("Diet").frame(width: 120, alignment: .leading)
                        Spacer()
                        SegmentedPicker(
                            items: DietType.allCases.map { $0.rawValue },
                            selected: Binding(
                                get: { form.diet.rawValue },
                                set: { form.diet = DietType(rawValue: $0) ?? .veg }
                            )
                        )
                    }

                YesNoRow(title: "Smoking", value: $form.smoking)
                YesNoRow(title: "Pan chewing", value: $form.panChewing)
                YesNoRow(title: "Gutkha", value: $form.gutkha)
                YesNoRow(title: "Thumb chewing", value: $form.thumbChewing)
                YesNoRow(title: "Tongue thrusting", value: $form.tongueThrusting)
                YesNoRow(title: "Nail biting", value: $form.nailBiting)
                YesNoRow(title: "Lip biting", value: $form.lipBiting)
                YesNoRow(title: "Mouth breathing", value: $form.mouthBreathing)
            }
        }
    }
}

// MARK: - PAGE 2 (Dental Status + Treatment/Notes)

struct DentalStatusPage: View {

    @EnvironmentObject private var form: CaseFormData

    @State private var upperTeeth: [Tooth] = [
        "18","17","16","15","14","13","12","11",
        "21","22","23","24","25","26","27","28"
    ].map { Tooth(number: $0) }

    @State private var lowerTeeth: [Tooth] = [
        "48","47","46","45","44","43","42","41",
        "31","32","33","34","35","36","37","38"
    ].map { Tooth(number: $0) }

    @State private var selectedToothIndex: (arch: String, index: Int)? = nil
    @State private var showConditionPicker = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {

                GlassPanel {
                    VStack(spacing: 16) {

                        Text("Dental Status")
                            .font(.headline)

                        ScrollView(.horizontal, showsIndicators: false) {
                            VStack(spacing: 18) {

                                ArchView(
                                    teeth: $upperTeeth,
                                    arch: "upper",
                                    selectedToothIndex: $selectedToothIndex,
                                    showConditionPicker: $showConditionPicker
                                )

                                Divider().opacity(0.3)

                                ArchView(
                                    teeth: $lowerTeeth,
                                    arch: "lower",
                                    selectedToothIndex: $selectedToothIndex,
                                    showConditionPicker: $showConditionPicker
                                )
                            }
                            .padding(.horizontal, 8)
                        }
                    }
                }

                GlassPanel {
                    Text("Treatment / Notes")
                        .font(.headline)

                    LabeledTextEditor(
                        "Treatment Suggestions",
                        text: $form.treatmentSuggestions,
                        height: 90
                    )

                    LabeledTextEditor(
                        "Notes",
                        text: $form.treatmentNotes,
                        height: 90
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .sheet(isPresented: $showConditionPicker) {
            ConditionPickerSheet { condition in
                if let selected = selectedToothIndex {
                    if selected.arch == "upper" {
                        upperTeeth[selected.index].condition = condition
                        form.dentalStatus[upperTeeth[selected.index].number] = condition.rawValue
                    } else {
                        lowerTeeth[selected.index].condition = condition
                        form.dentalStatus[lowerTeeth[selected.index].number] = condition.rawValue
                    }
                }
                showConditionPicker = false
            }
        }
        .onAppear {
            for i in upperTeeth.indices {
                if let raw = form.dentalStatus[upperTeeth[i].number], let cond = ToothCondition(rawValue: raw) {
                    upperTeeth[i].condition = cond
                }
            }
            for i in lowerTeeth.indices {
                if let raw = form.dentalStatus[lowerTeeth[i].number], let cond = ToothCondition(rawValue: raw) {
                    lowerTeeth[i].condition = cond
                }
            }
        }
    }
}

// MARK: - PAGE 4 (Missing Teeth + PDI)

struct MissingTeethPDIPage: View {

    @EnvironmentObject private var form: CaseFormData

    var body: some View {
        VStack(spacing: 12) {

            GlassPanel {
                Text("Missing Teeth / PDI")
                    .font(.headline)

                LabeledTextField("Missing Teeth*", text: $form.missingTeeth)
                LabeledTextField("Edentulousness", text: $form.edentulousness)

                LabeledTextField("ACP PDI Classification*", text: $form.acpPdiClassification)
                LabeledTextField("Abutment Evaluation - Adjunct Therapy*", text: $form.abutmentAdjunctTherapy)
                LabeledTextField("Abutment Evaluation - Inadequate Tooth Structure*", text: $form.abutmentInadequateToothStructure)
                LabeledTextField("Occlusal Evaluation", text: $form.occlusalEvaluation)
                LabeledTextField("Class IV Variant - Guarded Prognosis", text: $form.classIVVariant)
                LabeledTextField("Sieberts Edentulous Ridge Classifications", text: $form.siebertsClassification)
                LabeledTextField("Full Mouth Rehabilitation Required", text: $form.fullMouthRehabRequired)
            }
        }
    }
}

// MARK: - PAGE 5 (Ortho Assessment fields)

struct OrthoAssessmentPage: View {

    @EnvironmentObject private var form: CaseFormData

    var body: some View {
        VStack(spacing: 12) {

            GlassPanel {
                Text("Ortho Assessment")
                    .font(.headline)

                LabeledTextField("Head Shape*", text: $form.headShape)
                LabeledTextField("Face Shape*", text: $form.faceShape)
                LabeledTextField("Arch Shape*", text: $form.archShape)
                LabeledTextField("Palatal Vault*", text: $form.palatalVault)
                LabeledTextField("Dental Malocclusion*", text: $form.dentalMalocclusion)
                LabeledTextField("Skeletal Malocclusion", text: $form.skeletalMalocclusion)
                LabeledTextField("Chin Prominence", text: $form.chinProminence)
                LabeledTextField("Nasolabial Angle", text: $form.nasolabialAngle)
                LabeledTextField("Lip Examination", text: $form.lipExamination)
                LabeledTextField("Malocclusion features - Maxilla", text: $form.maxillaFeatures)
                LabeledTextField("Malocclusion features - Mandible", text: $form.mandibleFeatures)
                LabeledTextField("Interarch Relation", text: $form.interarchRelation)
                LabeledTextField("Individual Tooth Variations", text: $form.individualToothVariations)
            }
        }
    }
}

// MARK: - PAGE 6 (Periodontal chart placeholder)

struct PeriodontalChartPage: View {

    @EnvironmentObject private var form: CaseFormData

    private let upperTeeth = ["18","17","16","15","14","13","12","11","21","22","23","24","25","26","27","28"]
    private let lowerTeeth = ["48","47","46","45","44","43","42","41","31","32","33","34","35","36","37","38"]

    var body: some View {
        VStack(spacing: 12) {

            GlassPanel {
                Text("Periodontal Chart")
                    .font(.headline)

                ScrollView(.horizontal, showsIndicators: false) {
                    VStack(spacing: 10) {
                        PerioRow(label: "FUR", metric: "fur", teeth: upperTeeth)
                        PerioRow(label: "MOB", metric: "mob", teeth: upperTeeth)
                        PerioRow(label: "BOP", metric: "bop", teeth: upperTeeth)
                        PerioRow(label: "CAL", metric: "cal", teeth: upperTeeth)
                        PerioRow(label: "PD", metric: "pd", teeth: upperTeeth)

                        Divider().opacity(0.25)

                        PerioRow(label: "PD", metric: "pd", teeth: lowerTeeth)
                        PerioRow(label: "CAL", metric: "cal", teeth: lowerTeeth)
                        PerioRow(label: "BOP", metric: "bop", teeth: lowerTeeth)
                        PerioRow(label: "MOB", metric: "mob", teeth: lowerTeeth)
                        PerioRow(label: "FUR", metric: "fur", teeth: lowerTeeth)
                    }
                    .padding(.vertical, 8)
                }

                LabeledTextEditor("Notes", text: $form.perioNotes, height: 90)
            }
        }
    }
}

struct PerioRow: View {
    let label: String
    let metric: String
    let teeth: [String]

    @EnvironmentObject private var form: CaseFormData

    var body: some View {
        HStack(spacing: 8) {
            Text(label)
                .font(.caption.weight(.semibold))
                .frame(width: 44, alignment: .leading)
                .foregroundStyle(.secondary)

            HStack(spacing: 6) {
                ForEach(teeth, id: \.self) { tooth in
                    TextField("", text: binding(for: tooth))
                        .font(.caption2)
                        .multilineTextAlignment(.center)
                        .frame(width: 42, height: 28)
                        .background(Color.gray.opacity(0.10))
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                }
            }
        }
    }

    private func binding(for tooth: String) -> Binding<String> {
        Binding<String>(
            get: {
                let m = form.perioChart[tooth] ?? PerioMetrics()
                switch metric {
                case "fur": return m.fur
                case "mob": return m.mob
                case "bop": return m.bop
                case "cal": return m.cal
                case "pd": return m.pd
                default: return ""
                }
            },
            set: { val in
                var m = form.perioChart[tooth] ?? PerioMetrics()
                switch metric {
                case "fur": m.fur = val
                case "mob": m.mob = val
                case "bop": m.bop = val
                case "cal": m.cal = val
                case "pd": m.pd = val
                default: break
                }
                form.perioChart[tooth] = m
            }
        )
    }
}

// MARK: - PAGE 7 (Soft tissue + frenum)

struct SoftTissueExamPage: View {

    @EnvironmentObject private var form: CaseFormData

    private let palateOptions = ["Normal Class I", "High Arched", "Shallow", "Other"]

    var body: some View {
        VStack(spacing: 12) {

            GlassPanel {
                Text("Extra Oral Examination")
                    .font(.headline)

                TwoColFields(
                    leftTitle: "Facial Form", leftText: $form.facialForm,
                    rightTitle: "Profile Form", rightText: $form.profileForm
                )
                TwoColFields(
                    leftTitle: "Salivary Gland", leftText: $form.salivaryGland,
                    rightTitle: "Temporomandibular Joint", rightText: $form.tmJoint
                )
                TwoColFields(
                    leftTitle: "Cervical Lymph Nodes", leftText: $form.cervicalLymphNodes,
                    rightTitle: "Others", rightText: $form.others
                )
            }

            GlassPanel {
                Text("Intra Oral Soft Tissue Examination")
                    .font(.headline)

                TwoColFields(
                    leftTitle: "Lip", leftText: $form.lip,
                    rightTitle: "Gingiva", rightText: $form.gingiva
                )
                TwoColFields(
                    leftTitle: "Alveolar Mucosa", leftText: $form.alveolarMucosa,
                    rightTitle: "Labial / Buccal Mucosa", rightText: $form.labialBuccalMucosa
                )
                TwoColFields(
                    leftTitle: "Tongue", leftText: $form.tongue,
                    rightTitle: "Floor of the mouth", rightText: $form.floorOfMouth
                )

                VStack(alignment: .leading, spacing: 6) {
                    Text("Palate")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)

                    Picker("Palate", selection: $form.palate) {
                        ForEach(palateOptions, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.menu)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color.gray.opacity(0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }

                LabeledTextField("Oro Pharynx", text: $form.oroPharynx)

                Divider().opacity(0.25)

                Text("Frenum Classification")
                    .font(.headline)

                FrenumRow(title: "Labial Frenum Upper", value: $form.labialFrenumUpper)
                FrenumRow(title: "Labial Frenum Lower", value: $form.labialFrenumLower)
                FrenumRow(title: "Buccal Frenum Upper Left", value: $form.buccalFrenumUpperLeft)
                FrenumRow(title: "Buccal Frenum Upper Right", value: $form.buccalFrenumUpperRight)
                FrenumRow(title: "Buccal Frenum Lower Left", value: $form.buccalFrenumLowerLeft)
                FrenumRow(title: "Buccal Frenum Lower Right", value: $form.buccalFrenumLowerRight)

                LabeledTextField("Lingual Frenum", text: $form.lingualFrenum)
            }
        }
    }
}

// MARK: - Reusable UI components

struct LabeledTextField: View {
    let title: String
    @Binding var text: String

    init(_ title: String, text: Binding<String>) {
        self.title = title
        self._text = text
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)

            TextField(title, text: $text)
                .textInputAutocapitalization(.sentences)
                .autocorrectionDisabled(false)
                .padding()
                .background(Color.gray.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }
}

struct LabeledTextEditor: View {
    let title: String
    @Binding var text: String
    let height: CGFloat

    init(_ title: String, text: Binding<String>, height: CGFloat) {
        self.title = title
        self._text = text
        self.height = height
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)

            TextEditor(text: $text)
                .frame(height: height)
                .padding(10)
                .background(Color.gray.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }
}

struct YesNoRow: View {
    let title: String
    @Binding var value: YesNo

    var body: some View {
        HStack {
            Text(title)
                .frame(width: 140, alignment: .leading)
                .foregroundStyle(.secondary)

            Spacer()

            RadioPill(label: "Yes", isOn: value == .yes) { value = .yes }
            RadioPill(label: "No", isOn: value == .no) { value = .no }
        }
    }
}

struct FrenumRow: View {
    let title: String
    @Binding var value: FrenumClass

    var body: some View {
        HStack {
            Text(title)
                .frame(width: 190, alignment: .leading)
                .foregroundStyle(.secondary)

            Spacer()

            ForEach(FrenumClass.allCases) { c in
                RadioPill(label: c.rawValue, isOn: value == c) { value = c }
            }
        }
        .font(.subheadline)
    }
}

struct RadioPill: View {
    let label: String
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: isOn ? "largecircle.fill.circle" : "circle")
                Text(label)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(isOn ? Color.accentColor : Color.secondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(isOn ? Color.accentColor.opacity(0.12) : Color.gray.opacity(0.10))
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct SegmentedPicker: View {
    let items: [String]
    @Binding var selected: String

    init(items: [String], selected: Binding<String>) {
        self.items = items
        self._selected = selected
    }

    var body: some View {
        HStack(spacing: 8) {
            ForEach(items, id: \.self) { it in
                Button {
                    selected = it
                } label: {
                    Text(it)
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(selected == it ? Color.accentColor.opacity(0.18) : Color.gray.opacity(0.10))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct TwoColFields: View {
    let leftTitle: String
    @Binding var leftText: String
    let rightTitle: String
    @Binding var rightText: String

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(leftTitle)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)

                TextField(leftTitle, text: $leftText)
                    .padding()
                    .background(Color.gray.opacity(0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(rightTitle)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)

                TextField(rightTitle, text: $rightText)
                    .padding()
                    .background(Color.gray.opacity(0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
    }
}
