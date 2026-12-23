import SwiftUI
import UIKit

struct ActivationView: View {
    @Environment(\.appLanguage) private var language
    @EnvironmentObject private var activation: ActivationState
    @State private var keyInput = ""
    @State private var errorKey: String?
    @State private var didCopyDeviceCode = false
    @FocusState private var keyFieldFocused: Bool

    var body: some View {
        ZStack {
            AppTheme.pageBackground.ignoresSafeArea()

            VStack(spacing: 18) {
                Spacer(minLength: 0)

                Image(systemName: "key.horizontal.fill")
                    .font(.system(size: 44, weight: .semibold))
                    .foregroundStyle(AppTheme.accent)

                Text(language.text("activation.title"))
                    .font(.largeTitle.bold())

                Text(language.text("activation.subtitle"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                deviceCodeCard

                VStack(spacing: 12) {
                    TextField(language.text("activation.placeholder"), text: $keyInput)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .font(.system(.footnote, design: .monospaced))
                        .focused($keyFieldFocused)
                        .submitLabel(.go)
                        .onSubmit(activate)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(AppTheme.consoleBackground)
                        )

                    Button(action: activate) {
                        Text(language.text("activation.activate"))
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AppTheme.accent)
                    .disabled(keyInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }

                if let errorKey {
                    Text(language.text(errorKey))
                        .font(.footnote)
                        .foregroundStyle(.red)
                }

                Spacer(minLength: 0)

                Text(language.text("activation.footer"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(AppTheme.pageInset)
            .frame(maxWidth: 480)
        }
        .onAppear { keyFieldFocused = true }
    }

    private var deviceCodeCard: some View {
        VStack(spacing: 8) {
            Text(language.text("activation.device_code"))
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack(spacing: 10) {
                Text(DeviceIdentity.code)
                    .font(.system(.title3, design: .monospaced).weight(.semibold))
                    .textSelection(.enabled)

                Button {
                    UIPasteboard.general.string = DeviceIdentity.code
                    didCopyDeviceCode = true
                } label: {
                    Image(systemName: didCopyDeviceCode ? "checkmark" : "doc.on.doc")
                        .foregroundStyle(AppTheme.accent)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(language.text("activation.copy"))
            }

            Text(language.text("activation.device_hint"))
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(AppTheme.consoleBackground)
        )
    }

    private func activate() {
        guard !keyInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        if let error = activation.activate(with: keyInput) {
            errorKey = error.localizationKey
        } else {
            errorKey = nil
            keyInput = ""
        }
    }
}
