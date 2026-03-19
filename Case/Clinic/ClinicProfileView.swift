import SwiftUI

struct ClinicProfileView: View {

    @EnvironmentObject private var appState: AppState
    @State private var showLogoutAlert = false

    private var clinicName: String {
        ClinicSession.shared.clinicName
    }

    private var clinicId: String {
        ClinicSession.shared.clinicId
    }

    private var email: String {
        ClinicSession.shared.clinicEmail
    }

    var body: some View {
        ZStack {
            CaseCraftBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {

                    ClinicGlassCard {
                        HStack(spacing: 12) {

                            Image(systemName: "building.2.crop.circle.fill")
                                .font(.system(size: 56))
                                .foregroundStyle(.white.opacity(0.9))

                            VStack(alignment: .leading, spacing: 4) {

                                Text(clinicName.isEmpty ? "Clinic Name" : clinicName)
                                    .font(.title3.bold())
                                    .foregroundStyle(.white)

                                Text("Clinic ID: \(clinicId)")
                                    .font(.footnote)
                                    .foregroundStyle(.white.opacity(0.75))

                                Text(email.isEmpty ? "Email not available" : email)
                                    .font(.footnote)
                                    .foregroundStyle(.white.opacity(0.75))
                            }

                            Spacer()
                        }
                    }
                    .padding(.horizontal)

                    ClinicGlassCard {
                        VStack(alignment: .leading, spacing: 10) {

                            Text("Actions")
                                .font(.headline)
                                .foregroundStyle(.white)

                            Button(role: .destructive) {
                                showLogoutAlert = true
                            } label: {
                                HStack {
                                    Image(systemName: "rectangle.portrait.and.arrow.right")
                                    Text("Logout")
                                        .fontWeight(.semibold)
                                    Spacer()
                                }
                                .foregroundStyle(.white)
                                .padding(12)
                                .background(.red.opacity(0.18))
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                        }
                    }
                    .padding(.horizontal)

                    Spacer(minLength: 20)
                }
                .padding(.top, 14)
                .padding(.bottom, 26)
            }
        }
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)

        .alert("Logout", isPresented: $showLogoutAlert) {
            Button("Cancel", role: .cancel) {}

            Button("Logout", role: .destructive) {
                logout()
            }

        } message: {
            Text("Are you sure you want to logout?")
        }
    }

    private func logout() {
        // ✅ clear session
        ClinicSession.shared.clinicId = ""
        ClinicSession.shared.clinicName = ""
        ClinicSession.shared.clinicEmail = ""

        appState.screen = .landing
    }
}
