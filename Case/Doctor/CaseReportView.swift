import SwiftUI

struct CaseReportView: View {
    let item: CaseItem

    @StateObject private var form = CaseFormData()
    @State private var isLoading = true
    @State private var errorMessage = ""

    var body: some View {
        ZStack {
            CaseCraftBackground()

            if isLoading {
                ProgressView()
            } else if !errorMessage.isEmpty {
                Text(errorMessage)
                    .foregroundStyle(.white)
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {

                        headerCard
                        patientInfoCard
                        summaryCard
                        treatmentCard
                        orthoCard
                        softTissueCard

                        Spacer(minLength: 24)
                    }
                    .padding(16)
                }
            }
        }
        .navigationTitle("Case Report")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await loadCase()
        }
    }

    private var headerCard: some View {
        ClinicGlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Dental Case Report")
                    .font(.title3.bold())
                    .foregroundStyle(.white)

                Divider().opacity(0.25)

                HStack {
                    Label(item.caseId, systemImage: "doc.text.fill")
                        .foregroundStyle(.white)

                    Spacer()

                    StatusPill(text: item.status.rawValue, tint: item.status.tint)
                }

                Text(item.date)
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.75))
            }
        }
    }

    private var patientInfoCard: some View {
        ClinicGlassCard {
            VStack(alignment: .leading, spacing: 10) {
                sectionTitle("Patient Information")

                reportRow("Patient ID", item.patientId)
                reportRow("Patient Name", item.title)
            }
        }
    }

    private var summaryCard: some View {
        ClinicGlassCard {
            VStack(alignment: .leading, spacing: 10) {
                sectionTitle("Clinical Summary")

                reportRow("Chief Complaint", form.chiefComplaint)
                reportRow("Presenting Illness", form.presentingIllness)
                reportRow("Past Medical History", form.pastMedicalHistory)
                reportRow("Medication", form.medication)
                reportRow("Missing Teeth", form.missingTeeth)
            }
        }
    }

    private var treatmentCard: some View {
        ClinicGlassCard {
            VStack(alignment: .leading, spacing: 10) {
                sectionTitle("Treatment")

                reportRow("Treatment Suggestions", form.treatmentSuggestions)
                reportRow("Treatment Notes", form.treatmentNotes)
                reportRow("Surgical Contraindications", form.surgicalContraindications)
                reportRow("Teeth for Extraction", form.teethIndicatedForExtraction)
            }
        }
    }

    private var orthoCard: some View {
        ClinicGlassCard {
            VStack(alignment: .leading, spacing: 10) {
                sectionTitle("Ortho Assessment")

                reportRow("Head Shape", form.headShape)
                reportRow("Face Shape", form.faceShape)
                reportRow("Arch Shape", form.archShape)
                reportRow("Palatal Vault", form.palatalVault)
                reportRow("Dental Malocclusion", form.dentalMalocclusion)
                reportRow("Skeletal Malocclusion", form.skeletalMalocclusion)
            }
        }
    }

    private var softTissueCard: some View {
        ClinicGlassCard {
            VStack(alignment: .leading, spacing: 10) {
                sectionTitle("Soft Tissue")

                reportRow("Lip", form.lip)
                reportRow("Gingiva", form.gingiva)
                reportRow("Tongue", form.tongue)
                reportRow("Palate", form.palate)
                reportRow("Oro Pharynx", form.oroPharynx)
            }
        }
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.headline)
            .foregroundStyle(.white)
    }

    private func reportRow(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white.opacity(0.72))

            Text(value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "-" : value)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)

            Divider().opacity(0.14)
        }
    }

    private func loadCase() async {
        do {
            let res = try await CaseFormLoadAPI.shared.loadForm(caseId: item.caseId)

            guard let data = res.form else {
                await MainActor.run {
                    errorMessage = "Case form not found"
                    isLoading = false
                }
                return
            }

            await MainActor.run {
                form.chiefComplaint = data.chief_complaint ?? ""
                form.presentingIllness = data.presenting_illness ?? ""
                form.pastMedicalHistory = data.past_medical_history ?? ""
                form.medication = data.medication ?? ""

                form.treatmentSuggestions = data.treatment_suggestions ?? ""
                form.treatmentNotes = data.treatment_notes ?? ""

                form.surgicalContraindications = data.surgical_contraindications ?? ""
                form.teethIndicatedForExtraction = data.teeth_indicated_for_extraction ?? ""

                form.missingTeeth = data.missing_teeth ?? ""

                form.headShape = data.head_shape ?? ""
                form.faceShape = data.face_shape ?? ""
                form.archShape = data.arch_shape ?? ""
                form.palatalVault = data.palatal_vault ?? ""
                form.dentalMalocclusion = data.dental_malocclusion ?? ""
                form.skeletalMalocclusion = data.skeletal_malocclusion ?? ""

                form.lip = data.lip ?? ""
                form.gingiva = data.gingiva ?? ""
                form.tongue = data.tongue ?? ""
                form.palate = data.palate ?? ""
                form.oroPharynx = data.oro_pharynx ?? ""

                isLoading = false
            }
        } catch {
            await MainActor.run {
                errorMessage = "Failed to load case"
                isLoading = false
            }
        }
    }
}