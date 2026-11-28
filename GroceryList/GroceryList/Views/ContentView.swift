import SwiftUI

struct ContentView: View {
    @Environment(GroceryStore.self) private var store
    @Binding var showFloorMap: Bool
    @State private var editor: AddEditItemView.Mode?
    @State private var showLists = false
    @State private var showShare = false
    @State private var showTrip = false
    @State private var showRecipes = false
    @State private var showBarcode = false
    @State private var showMarketMap = false
    @FocusState private var searchFocused: Bool

    init(showFloorMap: Binding<Bool> = .constant(false)) {
        _showFloorMap = showFloorMap
    }

    private var favoriteItems: [GroceryItem] {
        store.items.filter(\.isFavorite).sorted {
            $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
        }
    }

    var body: some View {
        @Bindable var store = store

        NavigationStack {
            ZStack {
                AmbientBackground()

                if store.isEmpty {
                    VStack(spacing: 16) {
                        floorMapChip
                            .padding(.horizontal, 16)
                            .padding(.top, 12)
                        EmptyStateView { editor = .add }
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 18) {
                            ProgressHeroCard(
                                listName: store.activeList.name,
                                outstanding: store.outstandingCount,
                                completed: store.completedCount,
                                total: store.totalCount,
                                isTripMode: store.isTripMode,
                                onToggleTrip: {
                                    store.setTripMode(true)
                                    showTrip = true
                                }
                            )
                            .padding(.horizontal, 16)

                            searchField
                                .padding(.horizontal, 16)

                            floorMapChip
                                .padding(.horizontal, 16)

                            if !favoriteItems.isEmpty {
                                favoritesStrip
                            }

                            FavoritesChipBar()

                            LazyVStack(alignment: .leading, spacing: 16, pinnedViews: [.sectionHeaders]) {
                                ForEach(store.activeSections, id: \.category) { section in
                                    Section {
                                        ForEach(Array(section.items.enumerated()), id: \.element.id) { index, item in
                                            GroceryItemRow(
                                                item: item,
                                                index: index,
                                                onToggle: { store.toggleCompletion(id: item.id) },
                                                onEdit: { editor = .edit(item) },
                                                onDelete: { store.deleteItem(id: item.id) },
                                                onFavorite: { store.toggleFavorite(id: item.id) }
                                            )
                                            .padding(.horizontal, 16)
                                        }
                                    } header: {
                                        categoryHeader(section.category)
                                    }
                                }

                                if !store.completedItems.isEmpty {
                                    Section {
                                        ForEach(store.completedItems) { item in
                                            GroceryItemRow(
                                                item: item,
                                                onToggle: { store.toggleCompletion(id: item.id) },
                                                onEdit: { editor = .edit(item) },
                                                onDelete: { store.deleteItem(id: item.id) },
                                                onFavorite: { store.toggleFavorite(id: item.id) }
                                            )
                                            .padding(.horizontal, 16)
                                        }
                                    } header: {
                                        Text("Completed")
                                            .font(.caption.weight(.bold))
                                            .foregroundStyle(AppTheme.secondaryText)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .padding(.horizontal, 20)
                                            .padding(.top, 8)
                                            .background(AppTheme.canvas.opacity(0.9))
                                    }
                                }
                            }
                        }
                        .padding(.vertical, 12)
                        .padding(.bottom, 100)
                    }
                    .scrollDismissesKeyboard(.interactively)
                }

                if let toast = store.undoPayload {
                    VStack {
                        Spacer()
                        UndoToast(
                            message: toast.message,
                            onUndo: { store.performUndo() },
                            onDismiss: { store.dismissUndo() }
                        )
                        .padding(.bottom, 108)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(2)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { showLists = true } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "list.bullet.rectangle.portrait.fill")
                            Text(store.activeList.name)
                                .lineLimit(1)
                        }
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(AppTheme.ink)
                    }
                }
                ToolbarItem(placement: .principal) {
                    Text("GroceryList")
                        .font(.headline.weight(.bold))
                        .tracking(-0.4)
                        .foregroundStyle(AppTheme.ink)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button("Share list", systemImage: "square.and.arrow.up") {
                            showShare = true
                        }
                        Button("Add from recipe", systemImage: "fork.knife") {
                            showRecipes = true
                        }
                        Button("Scan barcode", systemImage: "barcode.viewfinder") {
                            showBarcode = true
                        }
                        Button("In-store map", systemImage: "square.grid.3x3.fill") {
                            showFloorMap = true
                        }
                        .disabled(store.isEmpty)
                        Button(
                            store.preferredMarket == nil ? "Directions to a market" : "Directions to \(store.preferredMarket!.name)",
                            systemImage: "map.fill"
                        ) {
                            showMarketMap = true
                        }
                        Button(
                            store.sortByAisle ? "Aisle sort: On" : "Aisle sort: Off",
                            systemImage: "arrow.up.arrow.down"
                        ) {
                            store.setSortByAisle(!store.sortByAisle)
                        }
                        Button("Clear completed", systemImage: "trash") {
                            store.clearCompleted()
                        }
                        .disabled(!store.hasCompletedItems)
                        Button("Trip mode", systemImage: "figure.walk") {
                            store.setTripMode(true)
                            showTrip = true
                        }
                        .disabled(store.isEmpty)
                    } label: {
                        Image(systemName: "ellipsis.circle.fill")
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(AppTheme.accent)
                            .font(.title3)
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                HStack {
                    Spacer()
                    Button { editor = .add } label: {
                        Label("Add item", systemImage: "plus")
                            .font(.headline.weight(.bold))
                            .padding(.horizontal, 22)
                            .padding(.vertical, 16)
                            .background(
                                Capsule()
                                    .fill(AppTheme.accent)
                                    .shadow(color: AppTheme.accent.opacity(0.45), radius: 18, y: 10)
                            )
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                    .padding(.trailing, 20)
                    .padding(.bottom, 6)
                }
                .allowsHitTesting(true)
            }
            .sheet(item: $editor) { mode in
                AddEditItemView(mode: mode)
            }
            .sheet(isPresented: $showLists) {
                ListsManagerView()
            }
            .sheet(isPresented: $showShare) {
                ShareSheet(items: [store.shareText])
            }
            .sheet(isPresented: $showRecipes) {
                RecipePickerView()
            }
            .sheet(isPresented: $showBarcode) {
                BarcodeScannerView()
            }
            .sheet(isPresented: $showMarketMap) {
                MarketMapView()
                    .presentationDetents([.large])
            }
            .fullScreenCover(isPresented: $showTrip, onDismiss: {
                store.setTripMode(false)
            }) {
                TripModeView()
            }
            .onAppear {
                if store.isTripMode { showTrip = true }
            }
        }
    }

    private var searchField: some View {
        @Bindable var store = store
        return HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(AppTheme.secondaryText)
            TextField("Search items, notes, categories…", text: $store.searchQuery)
                .focused($searchFocused)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            if !store.searchQuery.isEmpty {
                Button {
                    store.searchQuery = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background { PremiumCardBackground(radius: 18, material: true) }
    }

    private var floorMapChip: some View {
        let path = StoreFloorLayout.suggestedPath(for: store.items)
        return Button {
            showFloorMap = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "square.grid.3x3.fill")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(AppTheme.accent)
                    .frame(width: 42, height: 42)
                    .background(AppTheme.accentSoft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(store.isEmpty ? "Indoor store map" : "Indoor map · navigate aisles")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(AppTheme.ink)
                        .lineLimit(1)
                    Text(path.isEmpty
                         ? "Google Maps–style navigation inside the store"
                         : "Route: \(path.prefix(3).map(\.title).joined(separator: " → "))")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppTheme.secondaryText)
            }
            .padding(12)
            .background { PremiumCardBackground(radius: 20, material: true) }
        }
        .buttonStyle(.plain)
        .disabled(store.isEmpty)
        .opacity(store.isEmpty ? 0.55 : 1)
    }

    private var favoritesStrip: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Favorites")
                .font(.caption.weight(.bold))
                .foregroundStyle(AppTheme.secondaryText)
                .tracking(0.6)
                .textCase(.uppercase)
                .padding(.horizontal, 24)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(favoriteItems) { item in
                        Button {
                            store.toggleCompletion(id: item.id)
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "star.fill")
                                    .font(.caption.weight(.bold))
                                Text(item.name)
                                    .font(.subheadline.weight(.semibold))
                                    .strikethrough(item.isCompleted)
                            }
                            .foregroundStyle(item.isCompleted ? AppTheme.secondaryText : Color(hex: 0xB45309))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(
                                Capsule()
                                    .fill(Color(hex: 0xF59E0B).opacity(0.12))
                            )
                            .overlay(
                                Capsule()
                                    .strokeBorder(Color(hex: 0xF59E0B).opacity(0.28), lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    private func categoryHeader(_ category: GroceryCategory) -> some View {
        HStack(spacing: 8) {
            Image(systemName: category.symbolName)
                .foregroundStyle(AppTheme.categoryTint(category))
            Text(category.rawValue)
                .font(.caption.weight(.bold))
                .foregroundStyle(AppTheme.secondaryText)
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 6)
        .background(.ultraThinMaterial.opacity(0.001))
        .background(AppTheme.canvas.opacity(0.92))
    }
}
