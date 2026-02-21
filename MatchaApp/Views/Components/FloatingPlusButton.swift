import SwiftUI

struct FloatingPlusButton: View {
    let action: () -> Void

    var body: some View {
        VStack {
            Spacer()
            HStack {
                Spacer()
                Button(action: action) {
                    Image(systemName: "plus")
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background(Color.matchaOlive)
                        .clipShape(Circle())
                        .shadow(color: Color.shadowColor, radius: 8, x: 0, y: 4)
                }
                .padding(.trailing, 24)
                .padding(.bottom, 88) // above tab bar
            }
        }
    }
}
