import SwiftUI

struct TripModeView: View {
    @Environment(GroceryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var editor: AddEditItemView.Mode?
    @State private var showFloorMap = false

    private var outstanding: [GroceryItem] {
        store.items.filter { !$0.isCompleted }.sorted {
            if $0.isFavorite != $1.isFavorite { return $0.isFavorite && !$1.isFavorite }
            return $0.sortOrder < $1.sortOrder
        }
    }

    private var grabbed: [GroceryItem] {
        store.items.filter(\.isCompleted).sorted { $0.sortOrder < $1.sortOrder }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientBackground()
                ScrollView {
                    VStack(spacing: 18) {
                        ProgressHeroCard(
                            listName: store.activeList.name,
                            outstanding: outstanding.count,
                            completed: grabbed.count,
                            total: store.totalCount,
                            isTripMode: true,
                            onToggleTrip: {
                                store.setTripMode(false)
                                dismiss()
                            }
                        )
                        .padding(.horizontal, 16)

                        if outstanding.isEmpty {
                            TripCelebrationView()
                                .padding(.top, 32)
                        } else {
                            LazyVStack(spacing: 12) {
                                ForEach(Array(outstanding.enumerated()), id: \.element.id) { index, item in
                                    GroceryItemRow(
                                        item: item,
                                        index: index,
                                        tripMode: true,
                                        onToggle: { store.toggleCompletion(id: item.id) },
                                        onEdit: { editor = .edit(item) },
                                        onDelete: { store.deleteItem(id: item.id) },
                                        onFavorite: { store.toggleFavorite(id: item.id) }
                                    )
                                }
                            }
                            .padding(.horizontal, 16)
                        }

                        if !grabbed.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Grabbed")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(AppTheme.secondaryText)
                                    .tracking(0.6)
                                    .textCase(.uppercase)
                                    .padding(.horizontal, 20)
                                LazyVStack(spacing: 10) {
                                    ForEach(grabbed) { item in
                                        GroceryItemRow(
                                            item: item,
                                            tripMode: true,
                                            onToggle: { store.toggleCompletion(id: item.id) },
                                            onEdit: { editor = .edit(item) },
                                            onDelete: { store.deleteItem(id: item.id) },
                                            onFavorite: { store.toggleFavorite(id: item.id) }
                                        )
                                    }
                                }
                                .padding(.horizontal, 16)
                            }
                            .padding(.top, 8)
                        }
                    }
                    .padding(.vertical, 16)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Trip mode")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Exit") {
                        store.setTripMode(false)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showFloorMap = true
                    } label: {
                        Label("Store map", systemImage: "square.grid.3x3.fill")
                    }
                }
            }
            .fullScreenCover(isPresented: $showFloorMap) {
                StoreFloorMapView()
            }
            .sheet(item: $editor) { mode in
                AddEditItemView(mode: mode)
            }
        }
    }
}
