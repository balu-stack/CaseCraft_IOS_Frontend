import SwiftUI

struct RootView: View {

    @EnvironmentObject var appState: AppState

    var body: some View {
        switch appState.screen {

        case .splash:
            SplashView()

        case .landing:
            CaseCraftLoginLandingView()

        case .doctorLogin:
            DoctorLoginView()

        case .doctorDashboard:
            DoctorDashboardRootView()

        case .clinicLogin:
            ClinicLoginView()

        case .clinicDashboard:
            ClinicDashboardRootView()

        case .clinicRegister:
            NavigationStack {
                ClinicRegistrationView()
            }

        case .clinicForgotPassword:
            NavigationStack {
                ClinicForgotPasswordView()
            }
        }
    }
}
