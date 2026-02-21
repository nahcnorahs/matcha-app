import SwiftUI

struct SpotCard: View {
    let spot: Spot
    let aggregate: SpotAggregate?
    var onTap: (() -> Void)?

    var body: some View {
        Button(action: { onTap?() }) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(spot.name)
                            .font(.matchaHeadline)
                            .foregroundStyle(Color.clayBrown)
                            .lineLimit(1)
                        Text(spot.address ?? spot.city)
                            .font(.matchaCaption)
                            .foregroundStyle(Color.stoneGrey)
                            .lineLimit(1)
                    }
                    Spacer()
                    if spot.isPendingReview {
                        Text("Pending")
                            .font(.matchaCaption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.stoneGrey.opacity(0.15))
                            .foregroundStyle(Color.stoneGrey)
                            .clipShape(Capsule())
                    }
                }

                if let agg = aggregate {
                    HStack(spacing: 8) {
                        RatingChip(label: "Taste", value: agg.avgTaste, color: .tasteChip)
                        RatingChip(label: "Price", value: agg.avgPrice, color: .priceChip)
                        RatingChip(label: "Vibe", value: agg.avgPresentation, color: .presentationChip)
                        Spacer()
                        Text("\(agg.reviewCount) review\(agg.reviewCount == 1 ? "" : "s")")
                            .font(.matchaCaption)
                            .foregroundStyle(Color.stoneGrey)
                    }
                } else {
                    Text("No reviews yet")
                        .font(.matchaCaption)
                        .foregroundStyle(Color.stoneGrey)
                }
            }
            .padding(20)
            .background(Color.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: Color.shadowColor, radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }
}
