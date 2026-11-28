import MapKit
import SwiftUI

struct MarketMapView: View {
    @Environment(GroceryStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var location = MarketLocationManager()
    @State private var query = ""
    @State private var places: [MarketPlace] = []
    @State private var selected: MarketPlace?
    @State private var isSearching = false
    @State private var camera: MapCameraPosition = .automatic
    @State private var searchTask: Task<Void, Never>?

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientBackground()

                VStack(spacing: 0) {
                    mapBlock
                        .frame(maxHeight: .infinity)

                    bottomPanel
                }
            }
            .navigationTitle("Your market")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    if store.preferredMarket != nil {
                        Button("Clear") {
                            store.setPreferredMarket(nil)
                            selected = nil
                        }
                        .foregroundStyle(AppTheme.danger)
                    }
                }
            }
            .onAppear {
                location.request()
                seedPreferredPin()
                Task { await runSearch(forceGrocery: true) }
            }
            .onChange(of: location.coordinate?.latitude) { _, _ in
                if let coordinate = location.coordinate {
                    camera = .region(
                        MKCoordinateRegion(
                            center: coordinate,
                            latitudinalMeters: 4_500,
                            longitudinalMeters: 4_500
                        )
                    )
                    Task { await runSearch(forceGrocery: true) }
                }
            }
        }
    }

    private var mapBlock: some View {
        Map(position: $camera, selection: $selected) {
            UserAnnotation()

            if let preferred = store.preferredMarket {
                Annotation(preferred.name, coordinate: preferred.coordinate) {
                    preferredPin
                }
                .tag(MarketPlace(
                    id: preferred.id.uuidString,
                    name: preferred.name,
                    address: preferred.address,
                    coordinate: preferred.coordinate
                ))
            }

            ForEach(places) { place in
                Marker(place.name, systemImage: "cart.fill", coordinate: place.coordinate)
                    .tint(AppTheme.accent)
                    .tag(place)
            }
        }
        .mapStyle(.standard(elevation: .realistic))
        .mapControls {
            MapUserLocationButton()
            MapCompass()
            MapPitchToggle()
        }
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .shadow(color: .black.opacity(0.12), radius: 20, y: 10)
    }

    private var preferredPin: some View {
        ZStack {
            Circle()
                .fill(AppTheme.accent)
                .frame(width: 44, height: 44)
                .shadow(color: AppTheme.accent.opacity(0.45), radius: 12, y: 6)
            Image(systemName: "basket.fill")
                .foregroundStyle(.white)
                .font(.body.weight(.bold))
        }
    }

    private var bottomPanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            searchField

            if let preferred = store.preferredMarket {
                preferredCard(preferred)
            }

            if isSearching {
                ProgressView("Searching markets…")
                    .tint(AppTheme.accent)
                    .frame(maxWidth: .infinity)
            } else if places.isEmpty {
                Text(location.statusMessage)
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryText)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(places.prefix(12)) { place in
                            placeChip(place)
                        }
                    }
                }
            }

            if let selected {
                selectedActions(selected)
            }
        }
        .padding(16)
        .background {
            PremiumCardBackground(radius: 28, material: true)
        }
        .padding(.horizontal, 12)
        .padding(.bottom, 12)
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(AppTheme.secondaryText)
            TextField("Whole Foods, Costco, No Frills…", text: $query)
                .textInputAutocapitalization(.words)
                .submitLabel(.search)
                .onSubmit { Task { await runSearch(forceGrocery: false) } }
            if !query.isEmpty {
                Button {
                    query = ""
                    Task { await runSearch(forceGrocery: true) }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .buttonStyle(.plain)
            }
            Button {
                Task { await runSearch(forceGrocery: query.isEmpty) }
            } label: {
                Text("Search")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AppTheme.accent)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(AppTheme.canvas.opacity(0.7), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func preferredCard(_ market: PreferredMarket) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.seal.fill")
                .foregroundStyle(AppTheme.accent)
            VStack(alignment: .leading, spacing: 2) {
                Text("Preferred market")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppTheme.secondaryText)
                Text(market.name)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AppTheme.ink)
                if !market.address.isEmpty {
                    Text(market.address)
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 0)
            Button {
                openDirections(to: market.coordinate, name: market.name)
            } label: {
                Label("Go", systemImage: "arrow.triangle.turn.up.right.diamond.fill")
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(AppTheme.accentSoft, in: Capsule())
                    .foregroundStyle(AppTheme.accent)
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(AppTheme.accentSoft.opacity(0.55), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func placeChip(_ place: MarketPlace) -> some View {
        Button {
            selected = place
            camera = .region(
                MKCoordinateRegion(
                    center: place.coordinate,
                    latitudinalMeters: 1_200,
                    longitudinalMeters: 1_200
                )
            )
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(place.name)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AppTheme.ink)
                    .lineLimit(1)
                Text(place.address)
                    .font(.caption2)
                    .foregroundStyle(AppTheme.secondaryText)
                    .lineLimit(2)
            }
            .frame(width: 160, alignment: .leading)
            .padding(12)
            .background {
                PremiumCardBackground(radius: 16, material: false)
            }
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(
                        selected?.id == place.id ? AppTheme.accent : .clear,
                        lineWidth: 2
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private func selectedActions(_ place: MarketPlace) -> some View {
        HStack(spacing: 10) {
            Button {
                store.setPreferredMarket(place.asPreferredMarket())
            } label: {
                Label(
                    store.preferredMarket?.name == place.name ? "Saved" : "Set as my market",
                    systemImage: "mappin.and.ellipse"
                )
                .font(.subheadline.weight(.bold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(AppTheme.accent, in: Capsule())
                .foregroundStyle(.white)
            }
            .buttonStyle(.plain)

            Button {
                openDirections(to: place.coordinate, name: place.name)
            } label: {
                Image(systemName: "diamond.fill")
                    .font(.body.weight(.bold))
                    .frame(width: 48, height: 48)
                    .background(AppTheme.accentSoft, in: Circle())
                    .foregroundStyle(AppTheme.accent)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Open directions")
        }
    }

    private func seedPreferredPin() {
        if let preferred = store.preferredMarket {
            camera = .region(
                MKCoordinateRegion(
                    center: preferred.coordinate,
                    latitudinalMeters: 2_000,
                    longitudinalMeters: 2_000
                )
            )
            selected = MarketPlace(
                id: preferred.id.uuidString,
                name: preferred.name,
                address: preferred.address,
                coordinate: preferred.coordinate
            )
        }
    }

    private func runSearch(forceGrocery: Bool) async {
        searchTask?.cancel()
        let q = forceGrocery && query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? "grocery store"
            : query
        isSearching = true
        let coordinate = location.coordinate
        let results = await MarketSearch.groceryMarkets(near: coordinate, query: q)
        guard !Task.isCancelled else { return }
        places = results
        isSearching = false
        if results.isEmpty {
            location.statusMessage = "No markets found — try another name or city."
        } else if selected == nil, let first = results.first {
            selected = first
        }
    }

    private func openDirections(to coordinate: CLLocationCoordinate2D, name: String) {
        let placemark = MKPlacemark(coordinate: coordinate)
        let item = MKMapItem(placemark: placemark)
        item.name = name
        item.openInMaps(launchOptions: [
            MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving
        ])
    }
}

private extension PreferredMarket {
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
