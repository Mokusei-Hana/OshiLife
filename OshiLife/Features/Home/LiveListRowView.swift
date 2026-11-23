import SwiftUI

/// Modern Japanese Techo / TimeTree-inspired concert schedule row:
/// crisp day column + status accent stripe + clean metadata + square poster thumbnail.
struct LiveListRowView: View {
    @Environment(\.oshiPalette) private var palette
    let event: LiveEvent
    let imageStore: ImageStore
    let now: Date

    private var statusStripeColor: Color {
        switch event.status {
        case .planned: palette.primary
        case .attended: ThemeSystem.successColor
        case .cancelled: .secondary.opacity(0.45)
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            // Day column (pure numeric day so CJK "21日" never wraps onto two lines)
            VStack(spacing: 1) {
                Text(event.eventDate, format: .dateTime.month(.abbreviated))
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                Text("\(Calendar.current.component(.day, from: event.eventDate))")
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Text(event.eventDate, format: .dateTime.weekday(.abbreviated))
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .frame(width: 46)

            // Vertical status stripe
            Capsule()
                .fill(statusStripeColor)
                .frame(width: 3)
                .padding(.vertical, 6)

            // Event metadata
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    if !event.artistName.isEmpty {
                        Text(event.artistName)
                            .font(.caption.weight(.bold))
                            .foregroundStyle(palette.primary)
                            .lineLimit(1)
                    }

                    Spacer(minLength: 4)

                    StatusBadge(status: event.status, style: .compact)
                        .fixedSize()
                }

                Text(event.title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                HStack(spacing: 5) {
                    if !event.venue.isEmpty {
                        HStack(spacing: 3) {
                            Image(systemName: "mappin")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(ThemeSystem.locationColor)
                            Text(event.venue)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }

                    if !event.venue.isEmpty, event.startTime != nil {
                        Text("·")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.quaternary)
                    }

                    if let startTime = event.startTime {
                        Text(startTime, format: .dateTime.hour().minute())
                            .font(.system(.caption2, design: .monospaced, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .fixedSize()
                    }
                }

                if event.status == .planned, event.eventDate > now {
                    HStack(spacing: 4) {
                        Image(systemName: "timer")
                            .font(.system(size: 9, weight: .bold))
                        Text(event.eventDate, style: .relative)
                            .font(.caption2.weight(.semibold))
                            .monospacedDigit()
                            .lineLimit(1)
                    }
                    .foregroundStyle(palette.primary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // Crisp poster thumbnail
            CoverImageView(
                relativePath: event.coverImagePath,
                imageStore: imageStore,
                height: 62
            )
            .frame(width: 54, height: 62)
            .clipShape(.rect(cornerRadius: 10, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(palette.hairline, lineWidth: 0.75)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 82, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 11)
        .background(
            palette.surface,
            in: RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                .strokeBorder(palette.hairline, lineWidth: 1)
        }
        .shadow(color: palette.cardShadow, radius: 8, y: 2)
        .contentShape(.rect(cornerRadius: DesignRadius.medium))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text("card.accessibility \(event.artistName) \(event.title)"))
        .accessibilityIdentifier("eventListRow")
    }
}
