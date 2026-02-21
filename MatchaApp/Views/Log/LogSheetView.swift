import SwiftUI
import PhotosUI

struct LogSheetView: View {
    let prefilledSpot: Spot?
    @State private var vm = LogViewModel()
    @Environment(AppState.self) var appState
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {

                    // MARK: Spot Picker
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Spot")
                            .font(.matchaHeadline)
                            .foregroundStyle(Color.clayBrown)

                        if let spot = vm.prefilledSpot {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(spot.name)
                                        .font(.matchaBody)
                                        .foregroundStyle(Color.clayBrown)
                                    Text(spot.city)
                                        .font(.matchaCaption)
                                        .foregroundStyle(Color.stoneGrey)
                                }
                                Spacer()
                                Button { vm.prefilledSpot = nil } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(Color.stoneGrey)
                                }
                            }
                            .padding(14)
                            .background(Color.cardBackground)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        } else {
                            TextField("Search for a spot...", text: $vm.spotSearchQuery)
                                .matchaTextField()
                                .onChange(of: vm.spotSearchQuery) { _, newValue in
                                    Task { await vm.searchSpots(query: newValue) }
                                }

                            ForEach(vm.searchResults.prefix(5), id: \.id) { spot in
                                Button {
                                    vm.prefilledSpot = spot
                                    vm.searchResults = []
                                    vm.spotSearchQuery = ""
                                } label: {
                                    HStack {
                                        Text(spot.name)
                                            .font(.matchaBody)
                                            .foregroundStyle(Color.clayBrown)
                                        Spacer()
                                        Text(spot.city)
                                            .font(.matchaCaption)
                                            .foregroundStyle(Color.stoneGrey)
                                    }
                                    .padding(14)
                                    .background(Color.cardBackground)
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                                }
                            }
                        }
                    }

                    // MARK: Drink Name
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Drink name (optional)")
                            .font(.matchaHeadline)
                            .foregroundStyle(Color.clayBrown)
                        TextField("e.g. Iced ceremonial matcha latte", text: $vm.drinkName)
                            .matchaTextField()
                    }

                    // MARK: Ratings
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Ratings")
                            .font(.matchaHeadline)
                            .foregroundStyle(Color.clayBrown)
                        LabeledRating(label: "Taste", rating: $vm.tasteRating, color: .tasteChip)
                        LabeledRating(label: "Price", rating: $vm.priceRating, color: .priceChip)
                        LabeledRating(label: "Presentation", rating: $vm.presentationRating, color: .presentationChip)
                    }

                    // MARK: Taste Tags
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Taste profile")
                            .font(.matchaHeadline)
                            .foregroundStyle(Color.clayBrown)
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                            ForEach(AppUser.tasteTags, id: \.self) { tag in
                                TasteTagToggle(tag: tag, isSelected: vm.selectedTags.contains(tag)) {
                                    if vm.selectedTags.contains(tag) {
                                        vm.selectedTags.remove(tag)
                                    } else {
                                        vm.selectedTags.insert(tag)
                                    }
                                }
                            }
                        }
                    }

                    // MARK: Notes
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Notes (optional)")
                            .font(.matchaHeadline)
                            .foregroundStyle(Color.clayBrown)
                        TextField("How was it?", text: $vm.notes, axis: .vertical)
                            .lineLimit(4...8)
                            .matchaTextField()
                    }

                    // MARK: Photos
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Photos (optional)")
                            .font(.matchaHeadline)
                            .foregroundStyle(Color.clayBrown)
                        PhotosPicker(
                            selection: $vm.selectedPhotoItems,
                            maxSelectionCount: 4,
                            matching: .images
                        ) {
                            Label("Add photos", systemImage: "photo.badge.plus")
                                .font(.matchaBody)
                                .foregroundStyle(Color.matchaOlive)
                        }
                        .onChange(of: vm.selectedPhotoItems) { _, _ in
                            Task { await vm.loadPhotoData() }
                        }
                        if !vm.photoData.isEmpty {
                            Text("\(vm.photoData.count) photo\(vm.photoData.count == 1 ? "" : "s") selected")
                                .font(.matchaCaption)
                                .foregroundStyle(Color.stoneGrey)
                        }
                    }

                    if let error = vm.errorMessage {
                        Text(error)
                            .font(.matchaCaption)
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(20)
            }
            .background(Color.screenBackground)
            .navigationTitle("Log a drink")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.stoneGrey)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task {
                            if let userId = appState.currentUser?.id {
                                await vm.submit(userId: userId)
                            }
                        }
                    }
                    .font(.matchaHeadline)
                    .foregroundStyle(Color.matchaOlive)
                    .disabled(!vm.isValid || vm.prefilledSpot == nil || vm.isLoading)
                }
            }
            .onChange(of: vm.didSubmit) { _, submitted in
                if submitted { dismiss() }
            }
        }
        .onAppear {
            vm.prefilledSpot = prefilledSpot
        }
    }
}

struct LabeledRating: View {
    let label: String
    @Binding var rating: Int
    let color: Color

    var body: some View {
        HStack {
            Text(label)
                .font(.matchaBody)
                .foregroundStyle(Color.clayBrown)
                .frame(width: 110, alignment: .leading)
            StarRatingInput(rating: $rating, color: color)
            Spacer()
        }
    }
}
