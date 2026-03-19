//
//  CaseReportView.swift
//  Case
//
//  Created by SAIL L1 on 12/03/26.
//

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
                VStack(spacing: 14) {
                    ProgressView()
                        .tint(.white)
                    Text("Loading case report...")
                        .foregroundStyle(.white.opacity(0.82))
                        .font(.subheadline)
                }
            } else if !errorMessage.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 34))
                        .foregroundStyle(.yellow)

                    Text(errorMessage)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {

                        heroHeader

                        quickInsightsRow

                        reportSectionCard(
                            title: "Patient Summary",
                            icon: "person.text.rectangle.fill",
                            rows: [
                                ("Patient ID", item.patientId),
                                ("Patient Name", item.title),
                                ("Case ID", item.caseId),
                                ("Date", item.date)
                            ]
                        )

                        reportSectionCard(
                            title: "Clinical Findings",
                            icon: "cross.case.fill",
                            rows: [
                                ("Chief Complaint", form.chiefComplaint),
                                ("Presenting Illness", form.presentingIllness),
                                ("Past Medical History", form.pastMedicalHistory),
                                ("Medication", form.medication),
                                ("Missing Teeth", form.missingTeeth)
                            ]
                        )

                        reportSectionCard(
                            title: "Treatment Plan",
                            icon: "bandage.fill",
                            rows: [
                                ("Treatment Suggestions", form.treatmentSuggestions),
                                ("Treatment Notes", form.treatmentNotes),
                                ("Surgical Contraindications", form.surgicalContraindications),
                                ("Teeth for Extraction", form.teethIndicatedForExtraction)
                            ]
                        )

                        reportSectionCard(
                            title: "Ortho Assessment",
                            icon: "face.smiling.fill",
                            rows: [
                                ("Head Shape", form.headShape),
                                ("Face Shape", form.faceShape),
                                ("Arch Shape", form.archShape),
                                ("Palatal Vault", form.palatalVault),
                                ("Dental Malocclusion", form.dentalMalocclusion),
                                ("Skeletal Malocclusion", form.skeletalMalocclusion)
                            ]
                        )

                        reportSectionCard(
                            title: "Soft Tissue Exam",
                            icon: "heart.text.square.fill",
                            rows: [
                                ("Lip", form.lip),
                                ("Gingiva", form.gingiva),
                                ("Tongue", form.tongue),
                                ("Palate", form.palate),
                                ("Oro Pharynx", form.oroPharynx)
                            ]
                        )

                        Spacer(minLength: 24)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 14)
                    .padding(.bottom, 26)
                }
            }
        }
        .navigationTitle("Case Report")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await loadCase()
        }
    }

    private var heroHeader: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.20),
                            Color.white.opacity(0.08)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .stroke(Color.white.opacity(0.18), lineWidth: 1)
                )

            Circle()
                .fill(Color.cyan.opacity(0.18))
                .frame(width: 150, height: 150)
                .blur(radius: 24)
                .offset(x: 180, y: -30)

            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Dental Case Report")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)

                        Text("Clinical summary and important documented findings")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.78))
                    }

                    Spacer()

                    ZStack {
                        Circle()
                            .fill(.white.opacity(0.14))
                            .frame(width: 54, height: 54)

                        Image(systemName: "doc.text.image.fill")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                }

                Divider().overlay(.white.opacity(0.14))

                HStack(spacing: 12) {
                    infoChip(icon: "number.square.fill", text: item.caseId)
                    infoChip(icon: "calendar", text: item.date)
                }

                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Report Status")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.72))
                        StatusPill(text: item.status.rawValue, tint: item.status.tint)
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Patient")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.72))
                        Text(item.patientId)
                            .font(.headline)
                            .foregroundStyle(.white)
                    }
                }
            }
            .padding(22)
        }
    }

    private var quickInsightsRow: some View {
        HStack(spacing: 12) {
            miniInsightCard(
                title: "Complaint",
                value: compactText(form.chiefComplaint),
                icon: "stethoscope",
                accent: .cyan
            )

            miniInsightCard(
                title: "Missing Teeth",
                value: compactText(form.missingTeeth),
                icon: "mouth.fill",
                accent: .orange
            )

            miniInsightCard(
                title: "Medication",
                value: compactText(form.medication),
                icon: "pills.fill",
                accent: .green
            )
        }
    }

    private func miniInsightCard(title: String, value: String, icon: String, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(accent.opacity(0.18))
                    .frame(width: 34, height: 34)

                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(accent)
            }

            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white.opacity(0.74))

            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, minHeight: 118, alignment: .topLeading)
        .padding(14)
        .background(.white.opacity(0.10))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(.white.opacity(0.12), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private func reportSectionCard(title: String, icon: String, rows: [(String, String)]) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(.white.opacity(0.12))
                        .frame(width: 42, height: 42)

                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.white)

                    Text("Important documented details")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.65))
                }

                Spacer()
            }
            .padding(.horizontal, 18)
            .padding(.top, 18)
            .padding(.bottom, 14)

            Divider()
                .overlay(.white.opacity(0.10))
                .padding(.horizontal, 18)

            VStack(spacing: 0) {
                ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                    premiumRow(label: row.0, value: row.1)

                    if index != rows.count - 1 {
                        Divider()
                            .overlay(.white.opacity(0.08))
                            .padding(.leading, 18)
                    }
                }
            }
            .padding(.vertical, 4)
        }
        .background(.white.opacity(0.10))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(.white.opacity(0.12), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private func premiumRow(label: String, value: String) -> some View {
        HStack(alignment: .top, spacing: 16) {
            Text(label)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white.opacity(0.72))
                .frame(width: 152, alignment: .leading)

            Text(displayValue(value))
                .font(.subheadline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
    }

    private func infoChip(icon: String, text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundStyle(.white.opacity(0.9))
            Text(text)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(.white.opacity(0.10))
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .stroke(.white.opacity(0.10), lineWidth: 1)
        )
    }

    private func displayValue(_ value: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "-" : trimmed
    }

    private func compactText(_ value: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return "-" }
        return trimmed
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
