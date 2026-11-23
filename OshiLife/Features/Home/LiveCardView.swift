import SwiftUI

struct LiveCardView: View {
    @Environment(\.oshiPalette) private var palette
    let event: LiveEvent
    let imageStore: ImageStore

    var body: some View {
        HStack(spacing: 0) {
            CoverImageView(
                relativePath: event.coverImagePath,
                imageStore: imageStore,
                height: 132
            )
            .frame(width: 112)

            VStack(alignment: .leading, spacing: 8) {
                if !event.artistName.isEmpty {
                    Text(event.artistName)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(palette.primary)
                        .lineLimit(1)
                }

                Text(event.title)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)

                Label {
                    Text(event.eventDate, format: .dateTime.year().month().day().weekday())
                } icon: {
                    Image(systemName: "calendar")
                        .foregroundStyle(palette.primary)
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                if !event.venue.isEmpty {
                    VenueTag(venue: event.venue)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
        }
        .frame(minHeight: 132)
        .background {
            RoundedRectangle(cornerRadius: DesignRadius.large, style: .continuous)
                .fill(palette.surface)
                .background(
                    .ultraThinMaterial,
                    in: RoundedRectangle(cornerRadius: DesignRadius.large, style: .continuous)
                )
        }
        .clipShape(.rect(cornerRadius: DesignRadius.large, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: DesignRadius.large, style: .continuous)
                .strokeBorder(palette.hairline, lineWidth: 1)
        }
        .shadow(color: palette.cardShadow, radius: 12, y: 5)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text("card.accessibility \(event.artistName) \(event.title)"))
        .accessibilityIdentifier("eventCard")
    }
}
