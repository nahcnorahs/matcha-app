import SwiftUI

struct RatingChip: View {
    let label: String
    let value: Double
    let color: Color

    var body: some View {
        HStack(spacing: 4) {
            Text(label)
                .font(.matchaCaption)
            Text(String(format: "%.1f", value))
                .font(.spaceGrotesk(12, weight: .bold))
        }
        .foregroundStyle(color)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(color.opacity(0.12))
        .clipShape(Capsule())
    }
}

struct StarRatingInput: View {
    @Binding var rating: Int
    var color: Color = .matchaOlive

    var body: some View {
        HStack(spacing: 10) {
            ForEach(1...5, id: \.self) { star in
                Image(systemName: star <= rating ? "circle.fill" : "circle")
                    .foregroundStyle(star <= rating ? color : Color.stoneGrey)
                    .font(.title3)
                    .onTapGesture { rating = star }
            }
        }
    }
}
