import SwiftUI

enum PricoveryDebugToastPreference {
    static let defaultsKey = "pricovery.debug.toast.enabled"
    static let defaultValue = false

    static func enabled(in defaults: UserDefaults = .standard) -> Bool {
        defaults.object(forKey: defaultsKey) == nil ? defaultValue : defaults.bool(forKey: defaultsKey)
    }
}

struct AdvancedSettingsView: View {
    @AppStorage(PricoveryDebugToastPreference.defaultsKey) private var debugToastEnabled = PricoveryDebugToastPreference.defaultValue
    @AppStorage(JavaScriptRuntime.defaultsKey) private var javascriptRuntime = JavaScriptRuntime.defaultValue
    @Binding var youtubePatchMode: YouTubePatchMode
    let isRunning: Bool
    let onReinstallPackages: () -> Void

    @State private var showReinstallPrompt = false

    var body: some View {
        Form {
            Section {
                Picker("settings.advanced.javascript_runtime", selection: $javascriptRuntime) {
                    ForEach(JavaScriptRuntime.allCases) { runtime in
                        Text(runtime.title).tag(runtime)
                    }
                }
                .disabled(isRunning)
            } footer: {
                Text("settings.advanced.javascript_runtime.help")
            }

            Section {
                Toggle("Debug Toast", isOn: $debugToastEnabled)
                    .accessibilityHint("Show source scanning and refill progress in Tapes")
            } footer: {
                Text("Show diagnostic progress for scanning, learned steps and refills. Normal playback and error messages are not affected.")
            }

            Section {
                Picker("settings.advanced.youtube_patch_mode", selection: $youtubePatchMode) {
                    ForEach(YouTubePatchMode.allCases) { mode in
                        Text(mode.title)
                            .tag(mode)
                    }
                }
                .disabled(isRunning)
                .onChange(of: youtubePatchMode) {
                    showReinstallPrompt = true
                }
            }
        }
        .navigationTitle("settings.advanced.title")
        .navigationBarTitleDisplayMode(.inline)
        .alert("settings.advanced.reinstall_prompt.title", isPresented: $showReinstallPrompt) {
            Button("common.cancel", role: .cancel) {}
            Button("settings.advanced.reinstall") {
                onReinstallPackages()
            }
        } message: {
            Text("settings.advanced.reinstall_prompt.message")
        }
    }
}
