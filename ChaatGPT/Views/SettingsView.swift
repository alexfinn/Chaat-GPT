import SwiftUI

struct SettingsView: View {
    @AppStorage("claude_api_key") private var apiKey = ""
    @State private var draftKey     = ""
    @State private var showKey      = false
    @State private var savedToast   = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: MaterialTheme.Spacing.lg) {

                    // App icon card
                    appBrandCard

                    // API Key section
                    apiKeySection

                    // About section
                    aboutSection

                    Spacer()
                }
                .padding(MaterialTheme.Spacing.md)
            }
            .background(MaterialTheme.Colors.background.ignoresSafeArea())
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(MaterialTheme.Colors.primary)
                }
            }
            .onAppear { draftKey = apiKey }
            .overlay(alignment: .bottom) {
                if savedToast {
                    HStack {
                        Image(systemName: "checkmark.circle.fill").foregroundColor(.white)
                        Text("API key saved").foregroundColor(.white)
                    }
                    .font(MaterialTheme.Typography.bodyMedium)
                    .padding(MaterialTheme.Spacing.md)
                    .background(MaterialTheme.Colors.success)
                    .cornerRadius(MaterialTheme.Radius.md)
                    .materialShadow(.medium)
                    .padding(.bottom, 20)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(.easeInOut(duration: 0.25), value: savedToast)
        }
    }

    // MARK: - App Brand

    private var appBrandCard: some View {
        HStack(spacing: MaterialTheme.Spacing.md) {
            ZStack {
                RoundedRectangle(cornerRadius: MaterialTheme.Radius.md)
                    .fill(LinearGradient(
                        colors: [MaterialTheme.Colors.primary, MaterialTheme.Colors.primaryVariant],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ))
                    .frame(width: 64, height: 64)
                Text("🍛")
                    .font(.system(size: 36))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Chaat GPT")
                    .font(MaterialTheme.Typography.headlineSmall)
                    .foregroundColor(MaterialTheme.Colors.textPrimary)
                Text("Your AI Indian Cooking Companion")
                    .font(MaterialTheme.Typography.bodySmall)
                    .foregroundColor(MaterialTheme.Colors.textSecondary)
            }
            Spacer()
        }
        .padding(MaterialTheme.Spacing.md)
        .background(MaterialTheme.Colors.surface)
        .cornerRadius(MaterialTheme.Radius.lg)
        .materialShadow(.medium)
    }

    // MARK: - API Key

    private var apiKeySection: some View {
        VStack(alignment: .leading, spacing: MaterialTheme.Spacing.md) {
            SectionHeader(title: "Claude API Key",
                          subtitle: "Required for AI dish suggestions")

            // Key field
            VStack(alignment: .leading, spacing: MaterialTheme.Spacing.sm) {
                HStack {
                    if showKey {
                        TextField("sk-ant-...", text: $draftKey)
                            .font(MaterialTheme.Typography.bodySmall)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                    } else {
                        SecureField("sk-ant-...", text: $draftKey)
                            .font(MaterialTheme.Typography.bodySmall)
                    }
                    Button { showKey.toggle() } label: {
                        Image(systemName: showKey ? "eye.slash" : "eye")
                            .foregroundColor(MaterialTheme.Colors.textHint)
                    }
                }
                .padding(MaterialTheme.Spacing.md)
                .background(MaterialTheme.Colors.surface)
                .cornerRadius(MaterialTheme.Radius.md)
                .overlay(
                    RoundedRectangle(cornerRadius: MaterialTheme.Radius.md)
                        .stroke(apiKey.isEmpty ? MaterialTheme.Colors.error.opacity(0.5) : MaterialTheme.Colors.divider, lineWidth: 1)
                )

                if apiKey.isEmpty {
                    Label("No API key configured", systemImage: "exclamationmark.triangle.fill")
                        .font(MaterialTheme.Typography.bodySmall)
                        .foregroundColor(MaterialTheme.Colors.error)
                } else {
                    Label("API key saved", systemImage: "checkmark.circle.fill")
                        .font(MaterialTheme.Typography.bodySmall)
                        .foregroundColor(MaterialTheme.Colors.success)
                }
            }

            PrimaryButton(title: "Save API Key", icon: "key.fill") {
                apiKey = draftKey.trimmingCharacters(in: .whitespacesAndNewlines)
                savedToast = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) { savedToast = false }
            }
            .disabled(draftKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

            // Instructions
            VStack(alignment: .leading, spacing: MaterialTheme.Spacing.sm) {
                Text("How to get your API key:")
                    .font(MaterialTheme.Typography.labelMedium)
                    .foregroundColor(MaterialTheme.Colors.textSecondary)
                ForEach([
                    "1. Visit console.anthropic.com",
                    "2. Sign up or log in to your account",
                    "3. Go to API Keys and create a new key",
                    "4. Paste it above and tap Save"
                ], id: \.self) { step in
                    Text(step)
                        .font(MaterialTheme.Typography.bodySmall)
                        .foregroundColor(MaterialTheme.Colors.textHint)
                }
            }
            .padding(MaterialTheme.Spacing.md)
            .background(MaterialTheme.Colors.accent.opacity(0.08))
            .cornerRadius(MaterialTheme.Radius.md)
        }
        .padding(MaterialTheme.Spacing.md)
        .background(MaterialTheme.Colors.surface)
        .cornerRadius(MaterialTheme.Radius.lg)
        .materialShadow(.low)
    }

    // MARK: - About

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: MaterialTheme.Spacing.sm) {
            SectionHeader(title: "About")

            VStack(spacing: 0) {
                aboutRow(icon: "sparkles",       label: "AI Powered by Claude",  value: "Sonnet 4.6")
                Divider().padding(.leading, 44)
                aboutRow(icon: "fork.knife",     label: "Recipes included",       value: "12")
                Divider().padding(.leading, 44)
                aboutRow(icon: "flag",           label: "Indian regions",         value: "4")
                Divider().padding(.leading, 44)
                aboutRow(icon: "app.badge",      label: "Version",                value: "1.0.0")
            }
            .background(MaterialTheme.Colors.surface)
            .cornerRadius(MaterialTheme.Radius.md)
            .materialShadow(.low)
        }
        .padding(MaterialTheme.Spacing.md)
        .background(MaterialTheme.Colors.surface)
        .cornerRadius(MaterialTheme.Radius.lg)
        .materialShadow(.low)
    }

    private func aboutRow(icon: String, label: String, value: String) -> some View {
        HStack {
            Image(systemName: icon)
                .frame(width: 24)
                .foregroundColor(MaterialTheme.Colors.primary)
            Text(label)
                .font(MaterialTheme.Typography.bodyMedium)
                .foregroundColor(MaterialTheme.Colors.textPrimary)
            Spacer()
            Text(value)
                .font(MaterialTheme.Typography.bodyMedium)
                .foregroundColor(MaterialTheme.Colors.textSecondary)
        }
        .padding(MaterialTheme.Spacing.md)
    }
}
