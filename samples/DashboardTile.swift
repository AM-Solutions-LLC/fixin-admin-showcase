// Excerpt from fixin Admin's private source, shown for illustration. Trimmed in places.
// © 2026 AM Solutions, LLC. All rights reserved; see LICENSE in the repository root.

/// One tool: its headline number, what it means, and a click to open it.
private struct DashboardTile: View {
    let title: String
    let icon: String
    let tint: Color
    var value: String
    var caption: String
    var footnote: String? = nil
    /// 0…1; nil for no bar.
    var progress: Double? = nil
    var isLoading = false
    let action: () -> Void

    /// A flat fill rather than a material: six live blurs over a scrolling
    /// view are expensive to composite, and over this background they look
    /// the same.
    private static let cardFill = Color.white.opacity(0.07)

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 12) {
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(tint)
                        .frame(width: 40, height: 40)
                        .background(tint.opacity(0.18), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.white)
                        .lineLimit(1)

                    Spacer(minLength: 0)

                    Image(systemName: "arrow.up.right")
                        .foregroundStyle(.white.opacity(0.5))
                }

                VStack(alignment: .leading, spacing: 4) {
                    if isLoading {
                        HStack(spacing: 8) {
                            ProgressView().controlSize(.small)
                            Text("Checking…")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.72))
                        }
                        .frame(height: 36, alignment: .leading)
                    } else {
                        Text(value)
                            .font(.system(size: 30, weight: .semibold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .truncationMode(.middle)

                        Text(caption)
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.75))
                            .lineLimit(2)
                    }
                }

                if !isLoading {
                    if let progress {
                        ProgressView(value: min(max(progress, 0), 1))
                            .tint(tint)
                    }
                    if let footnote {
                        Text(footnote)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.6))
                            .lineLimit(2)
                    }
                }

                Spacer(minLength: 0)
            }
            // Laid out at full height, so a card with more text grows rather
            // than squeezing its contents to fit the row.
            .fixedSize(horizontal: false, vertical: true)
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 196, maxHeight: .infinity, alignment: .topLeading)
            .background(Self.cardFill, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(.white.opacity(0.12), lineWidth: 1)
            )
            .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens \(title)")
    }
}
