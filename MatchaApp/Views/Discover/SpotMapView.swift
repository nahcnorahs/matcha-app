import SwiftUI
import MapKit

struct SpotMapView: View {
    let spots: [Spot]
    let onSelect: (Spot) -> Void

    var body: some View {
        Map {
            ForEach(spots, id: \.id) { spot in
                Annotation(spot.name, coordinate: spot.coordinate) {
                    Button { onSelect(spot) } label: {
                        ZStack {
                            Circle()
                                .fill(Color.matchaOlive)
                                .frame(width: 36, height: 36)
                            Image(systemName: "cup.and.saucer.fill")
                                .foregroundStyle(.white)
                                .font(.caption)
                        }
                    }
                }
            }
        }
        .mapStyle(.standard(elevation: .flat))
    }
}
