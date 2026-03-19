import SwiftUI

struct CaseCraftLoginLandingView: View {

    enum Role: String, CaseIterable {
        case doctor = "Doctor"
        case clinic = "Clinic"
    }

    @EnvironmentObject var appState: AppState
    @State private var selectedRole: Role = .doctor

    @State private var logoFloat = false
    @State private var footerVisible = false
    @State private var footerPulse = false
    @State private var shimmerOffset: CGFloat = -320
    @State private var sparkleMove = false

    var body: some View {
        ZStack {
            backgroundLayer
            animatedGlowLayer

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    Spacer(minLength: 28)

                    headerSection

                    cardSection

                    Spacer(minLength: 16)

                    premiumPoweredFooter
                        .padding(.horizontal, 18)
                        .padding(.bottom, 28)
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                logoFloat = true
            }

            withAnimation(.easeOut(duration: 0.9).delay(0.2)) {
                footerVisible = true
            }

            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                footerPulse = true
            }

            shimmerOffset = -320
            withAnimation(.linear(duration: 2.4).repeatForever(autoreverses: false)) {
                shimmerOffset = 320
            }

            withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                sparkleMove = true
            }
        }
    }

    // MARK: - Background

    private var backgroundLayer: some View {
        LinearGradient(
            colors: [
                Color(red: 16/255, green: 20/255, blue: 52/255),
                Color(red: 29/255, green: 74/255, blue: 145/255),
                Color(red: 74/255, green: 176/255, blue: 209/255)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }

    private var animatedGlowLayer: some View {
        ZStack {
            Circle()
                .fill(Color.white.opacity(0.08))
                .frame(width: 300, height: 300)
                .blur(radius: 70)
                .offset(x: -130, y: -240)

            Circle()
                .fill(Color.cyan.opacity(0.14))
                .frame(width: 230, height: 230)
                .blur(radius: 70)
                .offset(x: 160, y: 250)

            Circle()
                .fill(Color.blue.opacity(0.12))
                .frame(width: 240, height: 240)
                .blur(radius: 80)
                .offset(x: sparkleMove ? -90 : -40, y: sparkleMove ? 160 : 120)

            RoundedRectangle(cornerRadius: 100)
                .fill(Color.white.opacity(0.05))
                .frame(width: 280, height: 280)
                .blur(radius: 80)
                .offset(x: sparkleMove ? 130 : 90, y: sparkleMove ? -170 : -140)
        }
        .ignoresSafeArea()
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(.white.opacity(0.16))
                    .frame(width: 102, height: 102)
                    .overlay(
                        Circle()
                            .stroke(.white.opacity(0.18), lineWidth: 1.2)
                    )
                    .shadow(color: .cyan.opacity(0.20), radius: 18)

                Circle()
                    .stroke(Color.white.opacity(0.16), lineWidth: 1.2)
                    .frame(width: 118, height: 118)
                    .scaleEffect(footerPulse ? 1.03 : 0.97)
                    .opacity(footerPulse ? 0.9 : 0.45)

                Image(systemName: "doc.text.magnifyingglass")
                    .font(.system(size: 42, weight: .semibold))
                    .foregroundColor(.white)
            }
            .offset(y: logoFloat ? -6 : 6)

            Text("CaseCraft")
                .font(.system(size: 35, weight: .bold, design: .rounded))
                .foregroundColor(.white)

            Text("AI-Enabled Smart Case Documentation")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.88))
        }
        .padding(.top, 8)
    }

    // MARK: - Card

    private var cardSection: some View {
        VStack(spacing: 18) {

            VStack(alignment: .leading, spacing: 10) {
                Text("Choose Login Type")
                    .font(.headline)
                    .foregroundColor(.white.opacity(0.95))

                HStack(spacing: 10) {
                    ForEach(Role.allCases, id: \.self) { role in
                        RolePill(
                            title: role.rawValue,
                            isSelected: selectedRole == role
                        ) {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                selectedRole = role
                            }
                        }
                    }
                }
            }

            Button {
                if selectedRole == .doctor {
                    appState.screen = .doctorLogin
                } else {
                    appState.screen = .clinicLogin
                }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: selectedRole == .doctor ? "stethoscope" : "building.2")
                    Text(selectedRole == .doctor ? "Continue as Doctor" : "Continue as Clinic")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(.white)
                .foregroundColor(.black)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: .black.opacity(0.18), radius: 18, x: 0, y: 10)
            }

            if selectedRole == .clinic {
                Button {
                    appState.screen = .clinicRegister
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "plus.circle.fill")
                        Text("Register Your Clinic")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(.white.opacity(0.18))
                    .foregroundColor(.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(.white.opacity(0.35), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            Divider().overlay(.white.opacity(0.25))

            VStack(spacing: 6) {
                Text(selectedRole == .doctor
                     ? "Doctors get credentials from their clinic."
                     : "Clinics can register and create doctor credentials.")
                .font(.footnote)
                .foregroundColor(.white.opacity(0.85))
                .multilineTextAlignment(.center)

                Text("Secure login • Privacy first")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.75))
            }
        }
        .padding(18)
        .background(.white.opacity(0.16))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(.white.opacity(0.22), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .padding(.horizontal, 18)
    }

    // MARK: - Redesigned Footer

    private var premiumPoweredFooter: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.16),
                            Color.white.opacity(0.08)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.30),
                                    Color.cyan.opacity(0.35),
                                    Color.white.opacity(0.18)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
                .shadow(
                    color: .cyan.opacity(footerPulse ? 0.22 : 0.10),
                    radius: 18,
                    x: 0,
                    y: 10
                )

            HStack(spacing: 14) {
                collegeLogoBadge

                VStack(alignment: .leading, spacing: 4) {
                    Text("Powered by")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.78))

                    Text("SIMATS ENGINEERING")
                        .font(.system(size: 17, weight: .black, design: .rounded))
                        .tracking(1.2)
                        .foregroundStyle(.white)

                    Text("Innovation • Research • Technology")
                        .font(.system(size: 10.5, weight: .medium, design: .rounded))
                        .foregroundStyle(.cyan.opacity(0.92))
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)

            elegantShimmer
        }
        .frame(height: 90)
        .opacity(footerVisible ? 1 : 0)
        .offset(y: footerVisible ? 0 : 24)
        .scaleEffect(footerVisible ? 1 : 0.96)
    }

    private var collegeLogoBadge: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.95),
                            Color.cyan.opacity(0.18)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 52, height: 52)
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.35), lineWidth: 1)
                )
                .shadow(color: .cyan.opacity(footerPulse ? 0.28 : 0.14), radius: 10)

            Image("simats_logo")
                .resizable()
                .scaledToFit()
                .frame(width: 34, height: 34)
        }
        .scaleEffect(footerPulse ? 1.03 : 0.98)
    }

    private var elegantShimmer: some View {
        GeometryReader { geo in
            LinearGradient(
                colors: [
                    .clear,
                    .white.opacity(0.0),
                    .white.opacity(0.18),
                    .white.opacity(0.0),
                    .clear
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .rotationEffect(.degrees(20))
            .frame(width: 80, height: geo.size.height * 1.6)
            .offset(x: shimmerOffset)
            .blendMode(.plusLighter)
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .allowsHitTesting(false)
    }
}

private struct RolePill: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .foregroundColor(isSelected ? .black : .white)
                .background(isSelected ? .white : .white.opacity(0.14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(.white.opacity(isSelected ? 0 : 0.25), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }
}
