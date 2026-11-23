import SwiftUI

struct LiveListRowView: View {
    @Environment(\.oshiPalette) private var palette
    let event: LiveEvent
    let imageStore: ImageStore
    let now: Date

    var body: some View {
        HStack(spacing: 14) {
            ZStack(alignment: .bottomLeading) {
                CoverImageView(
                    relativePath: event.coverImagePath,
                    imageStore: imageStore,
                    height: 98,
                    showsBottomScrim: true
                )
                .frame(width: 82)
                .clipShape(.rect(cornerRadius: DesignRadius.small, style: .continuous))

                VStack(spacing: -1) {
                    Text(event.eventDate, format: .dateTime.month(.abbreviated))
                        .font(.system(size: 8, weight: .bold, design: .rounded))
                        .textCase(.uppercase)
                    Text(event.eventDate, format: .dateTime.day())
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .monospacedDigit()
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .glassEffect(.regular.tint(.black.opacity(0.35)), in: .rect(cornerRadius: 8))
                .padding(5)
            }
            .frame(width: 82, height: 98)

            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .center, spacing: 6) {
                    if !event.artistName.isEmpty {
                        Text(event.artistName)
                            .font(.caption.weight(.bold))
                            .foregroundStyle(palette.primary)
                            .lineLimit(1)
                    }

                    Spacer(minLength: 4)

                    StatusBadge(status: event.status, style: .compact)
                }

                Text(event.title)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                HStack(spacing: 6) {
                    Text(event.eventDate, format: .dateTime.year().month().day().weekday())
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)

                    if let startTime = event.startTime {
                        Text("·")
                            .foregroundStyle(.tertiary)
                        Text(startTime, format: .dateTime.hour().minute())
                            .font(.caption.weight(.semibold))
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                }

                HStack(spacing: 6) {
                    if !event.venue.isEmpty {
                        VenueTag(venue: event.venue, style: .surface)
                    }

                    if event.status == .planned, event.eventDate > now {
                        HStack(spacing: 3) {
                            Image(systemName: "timer")
                                .font(.caption2.weight(.bold))
                            Text(event.eventDate, style: .relative)
                                .font(.caption2.weight(.semibold))
                                .monospacedDigit()
                                .lineLimit(1)
                        }
                        .foregroundStyle(palette.primary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(palette.background, in: .capsule)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity, minHeight: 98, alignment: .leading)
        .padding(11)
        .background {
            RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                .fill(palette.surface)
                .background(
                    .ultraThinMaterial,
                    in: RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                )
        }
        .overlay {
            RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [palette.specularTop.opacity(0.65), palette.hairline],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        }
        .shadow(color: palette.cardShadow, radius: 10, y: 4)
        .contentShape(.rect(cornerRadius: DesignRadius.medium))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text("card.accessibility \(event.artistName) \(event.title)"))
        .accessibilityIdentifier("eventListRow")
    }
}
