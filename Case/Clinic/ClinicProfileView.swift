import SwiftUI

struct ClinicProfileView: View {

    @EnvironmentObject private var appState: AppState
    @State private var showLogoutAlert = false
    @AppStorage("casecraft_dark_mode") private var isDarkMode = true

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
            backgroundLayer

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    headerCard
                    infoCard
                    actionCard
                    Spacer(minLength: 20)
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 28)
            }
        }
        .navigationTitle("Clinic Profile")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Logout", isPresented: $showLogoutAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Logout", role: .destructive) {
                logout()
            }
        } message: {
            Text("Are you sure you want to logout?")
        }
    }

    // MARK: - Background

    private var backgroundLayer: some View {
        ZStack {
            LinearGradient(
                colors: isDarkMode
                ? [
                    Color(red: 10/255, green: 16/255, blue: 34/255),
                    Color(red: 18/255, green: 36/255, blue: 68/255),
                    Color(red: 22/255, green: 72/255, blue: 110/255)
                ]
                : [
                    Color(red: 242/255, green: 247/255, blue: 255/255),
                    Color(red: 225/255, green: 236/255, blue: 250/255)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color.cyan.opacity(isDarkMode ? 0.14 : 0.08))
                .frame(width: 220, height: 220)
                .blur(radius: 50)
                .offset(x: -130, y: -240)

            Circle()
                .fill(Color.blue.opacity(isDarkMode ? 0.12 : 0.08))
                .frame(width: 240, height: 240)
                .blur(radius: 60)
                .offset(x: 140, y: -90)
        }
    }

    // MARK: - Cards

    private var headerCard: some View {
        ClinicPremiumCard(isDarkMode: isDarkMode) {
            VStack(spacing: 16) {
                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [.cyan, .blue],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 76, height: 76)
                            .shadow(color: .cyan.opacity(0.22), radius: 10, x: 0, y: 5)

                        Image(systemName: "building.2.crop.circle.fill")
                            .font(.system(size: 34, weight: .bold))
                            .foregroundStyle(.white)
                    }

                    VStack(alignment: .leading, spacing: 5) {
                        Text(clinicName.isEmpty ? "Clinic Name" : clinicName)
                            .font(.title3.bold())
                            .foregroundStyle(primaryText)

                        Text("Professional Clinic Workspace")
                            .font(.subheadline)
                            .foregroundStyle(secondaryText)

                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.seal.fill")
                            Text("Verified Workspace")
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.cyan)
                    }

                    Spacer()
                }

                Divider()
                    .overlay(.white.opacity(isDarkMode ? 0.12 : 0.25))

                HStack(spacing: 12) {
                    statTile(
                        title: "Clinic ID",
                        value: clinicId.isEmpty ? "--" : clinicId,
                        icon: "number.circle.fill"
                    )

                    statTile(
                        title: "Status",
                        value: "Active",
                        icon: "waveform.path.ecg.rectangle.fill"
                    )
                }
            }
        }
    }

    private var infoCard: some View {
        ClinicPremiumCard(isDarkMode: isDarkMode) {
            VStack(alignment: .leading, spacing: 14) {
                sectionTitle("Clinic Information", icon: "person.text.rectangle.fill")

                ClinicInfoRow(
                    icon: "building.2.fill",
                    title: "Clinic Name",
                    value: clinicName.isEmpty ? "Not available" : clinicName,
                    isDarkMode: isDarkMode
                )

                ClinicInfoRow(
                    icon: "number.square.fill",
                    title: "Clinic ID",
                    value: clinicId.isEmpty ? "Not available" : clinicId,
                    isDarkMode: isDarkMode
                )

                ClinicInfoRow(
                    icon: "envelope.fill",
                    title: "Email",
                    value: email.isEmpty ? "Email not available" : email,
                    isDarkMode: isDarkMode
                )
            }
        }
    }

    private var actionCard: some View {
        ClinicPremiumCard(isDarkMode: isDarkMode) {
            VStack(alignment: .leading, spacing: 14) {
                sectionTitle("Actions", icon: "bolt.fill")

                Button {
                    showLogoutAlert = true
                } label: {
                    HStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 14)
                                .fill(
                                    LinearGradient(
                                        colors: [.red, .pink],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 46, height: 46)

                            Image(systemName: "rectangle.portrait.and.arrow.right")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(.white)
                        }

                        VStack(alignment: .leading, spacing: 3) {
                            Text("Logout")
                                .font(.headline)
                                .foregroundStyle(primaryText)

                            Text("Sign out from this clinic account securely")
                                .font(.caption)
                                .foregroundStyle(secondaryText)
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(secondaryText)
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(tileFill)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(tileStroke, lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Helpers

    private func sectionTitle(_ text: String, icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundStyle(.cyan)

            Text(text)
                .font(.headline)
                .foregroundStyle(primaryText)

            Spacer()
        }
    }

    private func statTile(title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.cyan, .blue],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 28, height: 28)

                    Image(systemName: icon)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                }

                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(secondaryText)
            }

            Text(value)
                .font(.headline.bold())
                .foregroundStyle(primaryText)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(tileFill)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(tileStroke, lineWidth: 1)
        )
    }

    private var tileFill: LinearGradient {
        LinearGradient(
            colors: isDarkMode
            ? [Color.white.opacity(0.10), Color.white.opacity(0.05)]
            : [Color.white.opacity(0.92), Color.blue.opacity(0.04)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var tileStroke: Color {
        isDarkMode ? Color.white.opacity(0.12) : Color.white.opacity(0.45)
    }

    private var primaryText: Color {
        isDarkMode ? .white : Color.black.opacity(0.88)
    }

    private var secondaryText: Color {
        isDarkMode ? .white.opacity(0.72) : Color.black.opacity(0.58)
    }

    private func logout() {
        ClinicSession.shared.clinicId = ""
        ClinicSession.shared.clinicName = ""
        ClinicSession.shared.clinicEmail = ""
        appState.screen = .landing
    }
}

// MARK: - Reusable Card

struct ClinicPremiumCard<Content: View>: View {
    let isDarkMode: Bool
    let content: Content

    init(isDarkMode: Bool, @ViewBuilder content: () -> Content) {
        self.isDarkMode = isDarkMode
        self.content = content()
    }

    var body: some View {
        content
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 26)
                    .fill(.ultraThinMaterial)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 26)
                    .stroke(
                        LinearGradient(
                            colors: isDarkMode
                            ? [Color.white.opacity(0.22), Color.cyan.opacity(0.10)]
                            : [Color.white.opacity(0.75), Color.blue.opacity(0.08)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: .black.opacity(isDarkMode ? 0.22 : 0.08), radius: 14, x: 0, y: 8)
    }
}

// MARK: - Reusable Info Row

struct ClinicInfoRow: View {
    let icon: String
    let title: String
    let value: String
    let isDarkMode: Bool

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(
                        LinearGradient(
                            colors: [.cyan, .blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 44, height: 44)

                Image(systemName: icon)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(isDarkMode ? .white.opacity(0.66) : .black.opacity(0.56))

                Text(value)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(isDarkMode ? .white : .black.opacity(0.86))
                    .lineLimit(1)
            }

            Spacer()
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(
                    isDarkMode
                    ? Color.white.opacity(0.07)
                    : Color.white.opacity(0.72)
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(
                    isDarkMode ? Color.white.opacity(0.08) : Color.white.opacity(0.40),
                    lineWidth: 1
                )
        )
    }
}
