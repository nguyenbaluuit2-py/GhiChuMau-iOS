import SwiftUI
import LocalAuthentication

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("appLockEnabled") private var appLockEnabled = false
    @State private var unlocked = false
    @State private var isAuthenticating = false
    @State private var unlockError: String?

    var body: some View {
        Group {
            if appLockEnabled && !unlocked {
                lockedScreen
            } else {
                TabView {
                    NotesHomeView()
                        .tabItem { Label("Ghi chú", systemImage: "note.text") }
                    NotesCalendarView()
                        .tabItem { Label("Lịch", systemImage: "calendar") }
                    SettingsView()
                        .tabItem { Label("Cài đặt", systemImage: "gearshape") }
                }
                .tint(GCMDesign.accent)
            }
        }
        .onAppear { if appLockEnabled { authenticate() } }
        .onChange(of: appLockEnabled) { _, newValue in
            unlocked = !newValue
            if newValue { authenticate() }
        }
        .onChange(of: scenePhase) { _, newValue in
            if newValue == .background && appLockEnabled { unlocked = false }
            if newValue == .active && appLockEnabled && !unlocked { authenticate() }
        }
    }

    private var lockedScreen: some View {
        VStack(spacing: 22) {
            Spacer()
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 62))
                .foregroundStyle(.orange)
            Text("Ghi Chú Màu")
                .font(.largeTitle.bold())
            Text("Xác thực để xem ghi chú của bạn")
                .foregroundStyle(.secondary)
            if let unlockError {
                Text(unlockError).font(.footnote).foregroundStyle(.red)
                    .multilineTextAlignment(.center)
            }
            Button(action: authenticate) {
                Label("Mở khóa", systemImage: "faceid")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.orange)
            .disabled(isAuthenticating)
            .padding(.horizontal, 56)
            Spacer()
        }
        .padding()
    }

    private func authenticate() {
        guard !isAuthenticating else { return }
        isAuthenticating = true
        let context = LAContext()
        context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "Mở khóa Ghi Chú Màu") { success, error in
            DispatchQueue.main.async {
                isAuthenticating = false
                unlocked = success
                unlockError = success ? nil : (error?.localizedDescription ?? "Không thể xác thực")
            }
        }
    }
}
