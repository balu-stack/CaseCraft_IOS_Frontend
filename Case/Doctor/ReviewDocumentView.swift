import SwiftUI

struct ReviewDocumentView: View {

    @EnvironmentObject private var form: CaseFormData
    @Environment(\.dismiss) private var dismiss

    @State private var pdfURL: URL? = nil
    @State private var showShare = false
    @State private var showPdfError = false
    @State private var pdfErrorMsg = ""

    @State private var showSubmitAlert = false
    @State private var submitAlertMsg = ""
    @State private var isSubmitting = false

    var body: some View {
        ZStack {
            CaseCraftBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {

                    documentCard

                    VStack(spacing: 12) {

                        HStack(spacing: 12) {

                            Button {
                                dismiss()
                            } label: {
                                Label("Edit", systemImage: "pencil")
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(.white.opacity(0.14))
                                    .foregroundStyle(.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                            }

                            Button {
                                if let url = CasePDFExporter.export(form: form) {
                                    pdfURL = url
                                    showShare = true
                                } else {
                                    pdfErrorMsg = "PDF generation failed. Please try again."
                                    showPdfError = true
                                }
                            } label: {
                                Label("Download PDF", systemImage: "arrow.down.doc")
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(.white)
                                    .foregroundStyle(.black)
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                            }
                        }

                        Button {
                            submitCase(caseId: CaseSession.shared.caseId)
                        } label: {
                            HStack(spacing: 10) {
                                if isSubmitting {
                                    ProgressView().tint(.white)
                                } else {
                                    Image(systemName: "checkmark.seal.fill")
                                }

                                Text(isSubmitting ? "Submitting..." : "Final Submit")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(.green.opacity(0.85))
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                        .disabled(isSubmitting)
                        .opacity(isSubmitting ? 0.75 : 1.0)
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.top, 12)
                .padding(.bottom, 26)
            }
        }
        .navigationTitle("Review")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showShare) {
            if let url = pdfURL {
                ShareSheet(items: [url])
            }
        }
        .alert("PDF Error", isPresented: $showPdfError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(pdfErrorMsg)
        }
        .alert("CaseCraft", isPresented: $showSubmitAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(submitAlertMsg)
        }
    }

    private func submitCase(caseId: String) {
        let trimmed = caseId.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmed.isEmpty else {
            submitAlertMsg = "Case ID missing. Please start documentation again."
            showSubmitAlert = true
            return
        }

        isSubmitting = true
        let req = form.toSaveRequest(caseId: trimmed, isFinalSubmit: true)

        Task {
            do {
                let res = try await CaseFormAPI.shared.saveForm(req: req)

                await MainActor.run {
                    isSubmitting = false
                    submitAlertMsg = res.message
                    showSubmitAlert = true
                }
            } catch {
                await MainActor.run {
                    isSubmitting = false
                    submitAlertMsg = "Failed to save case: \(error.localizedDescription)"
                    showSubmitAlert = true
                }
            }
        }
    }

    private var documentCard: some View {
        ClinicGlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("Case Documentation")
                    .font(.title3.bold())
                    .foregroundStyle(.white)

                Divider().opacity(0.25)

                docSection("Case History") {
                    docRow("Chief Complaint", form.chiefComplaint)
                    docRow("Presenting Illness", form.presentingIllness)
                    docRow("Past Medical History", form.pastMedicalHistory)
                    docRow("Medication", form.medication)
                }

                docSection("Dental / Treatment") {
                    docRow("Treatment Suggestions", form.treatmentSuggestions)
                    docRow("Notes", form.treatmentNotes)
                }

                docSection("Ortho Assessment") {
                    docRow("Head Shape", form.headShape)
                    docRow("Face Shape", form.faceShape)
                    docRow("Arch Shape", form.archShape)
                    docRow("Palatal Vault", form.palatalVault)
                }
            }
        }
        .padding(.horizontal, 16)
    }

    private func docSection(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundStyle(.white)
                .padding(.top, 6)
            content()
        }
    }

    private func docRow(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white.opacity(0.75))
            Text(value.isEmpty ? "-" : value)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            Divider().opacity(0.15)
        }
    }
}
