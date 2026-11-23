import SwiftUI

/// Full-bleed Tokyo concert poster card with floating Liquid Glass overlays
/// and an editorial bottom info dock.
struct HomeEventCarouselCard: View {
    @Environment(\.oshiPalette) private var palette
    let event: LiveEvent
    let imageStore: ImageStore
    let width: CGFloat
    let now: Date

    var body: some View {
        ZStack {
            CoverImageView(
                relativePath: event.coverImagePath,
                imageStore: imageStore,
                height: 452,
                showsBottomScrim: true
            )

            VStack(alignment: .leading, spacing: 0) {
                // Top floating Liquid Glass bar
                HStack(alignment: .center) {
                    DateStampBadge(date: event.eventDate, style: .glass)
                    Spacer(minLength: 8)
                    StatusBadge(status: event.status, style: .glassOverlay)
                }
                .padding(16)

                Spacer()

                // Bottom editorial typography & countdown dock
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 6) {
                        if !event.artistName.isEmpty {
                            Text(event.artistName)
                                .font(.caption.weight(.bold))
                                .foregroundStyle(palette.onAccent)
                                .lineLimit(1)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(palette.primary, in: .capsule)
                        }

                        if let selectedTicket = event.selectedTicket {
                            HStack(spacing: 4) {
                                Image(systemName: "ticket.fill")
                                    .font(.caption2.weight(.bold))
                                Text(selectedTicket.name)
                                    .font(.caption2.weight(.semibold))
                                    .lineLimit(1)
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .glassEffect(.regular.tint(.black.opacity(0.28)), in: .capsule)
                        }
                    }

                    Text(event.title)
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    HStack(alignment: .bottom, spacing: 10) {
                        VStack(alignment: .leading, spacing: 4) {
                            if !event.venue.isEmpty {
                                HStack(spacing: 4) {
                                    Image(systemName: "mappin")
                                        .font(.caption2.weight(.bold))
                                    Text(event.venue)
                                        .font(.caption.weight(.medium))
                                        .lineLimit(1)
                                }
                                .foregroundStyle(.white.opacity(0.86))
                            }

                            HStack(spacing: 6) {
                                Text(event.eventDate, format: .dateTime.year().month().day().weekday())
                                if let startTime = event.startTime {
                                    Text("·")
                                    Text(startTime, format: .dateTime.hour().minute())
                                        .monospacedDigit()
                                }
                            }
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(.white.opacity(0.70))
                        }

                        Spacer(minLength: 6)

                        if event.status == .planned, event.eventDate > now {
                            VStack(alignment: .trailing, spacing: 1) {
                                Text("LIVE IN")
                                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                                    .tracking(1.2)
                                    .foregroundStyle(.white.opacity(0.72))
                                Text(EventCountdownFormatter.shortText(until: event.eventDate, now: now))
                                    .font(.system(size: 18, weight: .heavy, design: .rounded))
                                    .monospacedDigit()
                                    .foregroundStyle(.white)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .glassEffect(.regular.tint(.black.opacity(0.32)), in: .rect(cornerRadius: 14))
                        }
                    }
                }
                .padding(18)
            }
        }
        .frame(width: width, height: 452)
        .clipShape(.rect(cornerRadius: DesignRadius.hero, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: DesignRadius.hero, style: .continuous)
                .strokeBorder(Color.white.opacity(palette.colorScheme == .dark ? 0.14 : 0.24), lineWidth: 1)
        }
        .shadow(color: palette.cardShadow.opacity(1.6), radius: 18, y: 8)
        .contentShape(.rect(cornerRadius: DesignRadius.hero))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text("card.accessibility \(event.artistName) \(event.title)"))
        .accessibilityIdentifier("eventCard")
    }
}

/// Japanese Cheki / Gallery Zine framed memory card for attended live events.
struct HistoricalEventCard: View {
    @Environment(\.oshiPalette) private var palette
    let event: LiveEvent
    let imageStore: ImageStore

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .topTrailing) {
                CoverImageView(
                    relativePath: event.coverImagePath,
                    imageStore: imageStore,
                    height: 152
                )
                .clipShape(.rect(cornerRadius: DesignRadius.small, style: .continuous))

                Image(systemName: "checkmark.seal.fill")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(6)
                    .glassEffect(.regular.tint(ThemeSystem.successColor.opacity(0.45)), in: .circle)
                    .padding(8)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(event.eventDate, format: .dateTime.year().month(.twoDigits).day(.twoDigits))
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)

                if !event.artistName.isEmpty {
                    Text(event.artistName)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(palette.primary)
                        .lineLimit(1)
                }

                Text(event.title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                if !event.venue.isEmpty {
                    Text(event.venue)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 4)
        }
        .padding(9)
        .frame(width: 204, alignment: .topLeading)
        .background(
            palette.surface,
            in: RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                .strokeBorder(palette.hairline, lineWidth: 1)
        }
        .shadow(color: palette.cardShadow, radius: 10, y: 4)
        .contentShape(.rect(cornerRadius: DesignRadius.medium))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text("card.accessibility \(event.artistName) \(event.title)"))
        .accessibilityIdentifier("historicalEventCard")
    }
}
