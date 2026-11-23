import SwiftUI

struct HomeEventCarouselCard: View {
    @Environment(\.oshiPalette) private var palette
    let event: LiveEvent
    let imageStore: ImageStore
    let width: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack {
                CoverImageView(
                    relativePath: event.coverImagePath,
                    imageStore: imageStore,
                    height: 300,
                    showsBottomScrim: true
                )

                // Top floating Liquid Glass date + status badges
                VStack {
                    HStack(alignment: .top) {
                        DateStampBadge(date: event.eventDate, style: .glass)

                        Spacer(minLength: 8)

                        StatusBadge(status: event.status, style: .glassOverlay)
                    }
                    .padding(14)

                    Spacer()

                    // Bottom poster overlay with artist eyebrow + venue
                    HStack(alignment: .bottom, spacing: 8) {
                        if !event.artistName.isEmpty {
                            Text(event.artistName)
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .glassEffect(.regular.tint(palette.primary.opacity(0.32)), in: .capsule)
                        }

                        Spacer(minLength: 4)

                        if let selectedTicket = event.selectedTicket {
                            HStack(spacing: 4) {
                                Image(systemName: "ticket.fill")
                                    .font(.caption2.weight(.bold))
                                Text(selectedTicket.name)
                                    .font(.caption2.weight(.bold))
                                    .lineLimit(1)
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 5)
                            .glassEffect(.regular.tint(.black.opacity(0.28)), in: .capsule)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 12)
                }
            }
            .frame(height: 300)
            .clipped()

            VStack(alignment: .leading, spacing: 10) {
                Text(event.title)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                HStack(spacing: 8) {
                    if !event.venue.isEmpty {
                        VenueTag(venue: event.venue, style: .surface)
                    }

                    if let startTime = event.startTime {
                        HStack(spacing: 4) {
                            Image(systemName: "clock.fill")
                                .font(.caption2)
                                .foregroundStyle(palette.primary)
                            Text(startTime, format: .dateTime.hour().minute())
                                .font(.caption.weight(.semibold))
                                .monospacedDigit()
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(palette.background, in: .capsule)
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 16)
            .padding(.bottom, 10)
            .frame(maxWidth: .infinity, minHeight: 108, alignment: .topLeading)
        }
        .frame(width: width)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text("card.accessibility \(event.artistName) \(event.title)"))
        .accessibilityIdentifier("eventCard")
    }
}

/// Collectible photocard / cheki-inspired memory card for attended live events.
struct HistoricalEventCard: View {
    @Environment(\.oshiPalette) private var palette
    let event: LiveEvent
    let imageStore: ImageStore

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                CoverImageView(
                    relativePath: event.coverImagePath,
                    imageStore: imageStore,
                    height: 138,
                    showsBottomScrim: true
                )

                HStack {
                    Text(event.eventDate, format: .dateTime.year().month(.twoDigits).day(.twoDigits))
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .glassEffect(.regular.tint(.black.opacity(0.30)), in: .capsule)

                    Spacer()

                    Image(systemName: "checkmark.seal.fill")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(ThemeSystem.successColor)
                        .padding(5)
                        .glassEffect(.regular, in: .circle)
                }
                .padding(10)
            }
            .frame(height: 138)
            .clipped()

            VStack(alignment: .leading, spacing: 4) {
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
                    HStack(spacing: 4) {
                        Image(systemName: "mappin.and.ellipse")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(ThemeSystem.locationColor)
                        Text(event.venue)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    .padding(.top, 2)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 82, alignment: .topLeading)
        }
        .frame(width: 212)
        .background {
            RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                .fill(palette.surface)
                .background(
                    .ultraThinMaterial,
                    in: RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                )
        }
        .clipShape(.rect(cornerRadius: DesignRadius.medium, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [palette.specularTop.opacity(0.7), palette.hairline],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        }
        .shadow(color: palette.cardShadow, radius: 12, y: 6)
        .contentShape(.rect(cornerRadius: DesignRadius.medium))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text("card.accessibility \(event.artistName) \(event.title)"))
        .accessibilityIdentifier("historicalEventCard")
    }
}
