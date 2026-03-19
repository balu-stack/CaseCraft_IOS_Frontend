import SwiftUI

struct ClinicCaseDetailView: View {
    let caseItem: ClinicCaseItem

    var body: some View {
        ZStack {
            CaseCraftBackground()

            VStack(spacing: 14) {
                ClinicGlassCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(caseItem.caseId)
                            .font(.title2.bold())
                            .foregroundStyle(.white)

                        Text("Patient ID: \(caseItem.patientId)")
                            .foregroundStyle(.white.opacity(0.75))

                        Text("Doctor ID: \(caseItem.doctorId)")
                            .foregroundStyle(.white.opacity(0.75))

                        Text("Status: \(caseItem.status)")
                            .foregroundStyle(.white.opacity(0.75))

                        Text("Updated At: \(caseItem.updatedAt)")
                            .foregroundStyle(.white.opacity(0.75))
                    }
                }

                Spacer()
            }
            .padding()
        }
        .navigationTitle("Case Detail")
        .navigationBarTitleDisplayMode(.inline)
    }
}
