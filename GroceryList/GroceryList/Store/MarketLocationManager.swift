// MarketLocationManager.swift
// CoreLocation wrapper for the in-app grocery market map.

import CoreLocation
import Foundation
import MapKit
import Observation

@Observable
final class MarketLocationManager: NSObject, CLLocationManagerDelegate {
    var authorization: CLAuthorizationStatus = .notDetermined
    var coordinate: CLLocationCoordinate2D?
    var statusMessage = "Find grocery markets near you."

    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        authorization = manager.authorizationStatus
    }

    func request() {
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedAlways, .authorizedWhenInUse:
            manager.startUpdatingLocation()
        case .denied, .restricted:
            statusMessage = "Location is off — search still works for a city or store name."
        @unknown default:
            break
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorization = manager.authorizationStatus
        switch manager.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            manager.startUpdatingLocation()
            statusMessage = "Looking for grocery markets nearby…"
        case .denied, .restricted:
            statusMessage = "Location is off — search still works for a city or store name."
        default:
            break
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        coordinate = location.coordinate
        manager.stopUpdatingLocation()
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        statusMessage = "Couldn’t read location — try searching by store name."
    }
}

struct MarketPlace: Identifiable, Hashable {
    var id: String
    var name: String
    var address: String
    var coordinate: CLLocationCoordinate2D

    func asPreferredMarket() -> PreferredMarket {
        PreferredMarket(
            name: name,
            address: address,
            latitude: coordinate.latitude,
            longitude: coordinate.longitude
        )
    }

    static func == (lhs: MarketPlace, rhs: MarketPlace) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

enum MarketSearch {
    /// Humber / northwest Toronto fallback when Simulator has no GPS fix.
    static let fallbackCoordinate = CLLocationCoordinate2D(latitude: 43.7289, longitude: -79.6070)

    static func groceryMarkets(
        near coordinate: CLLocationCoordinate2D?,
        query: String
    ) async -> [MarketPlace] {
        let request = MKLocalSearch.Request()
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        request.naturalLanguageQuery = trimmed.isEmpty ? "grocery store supermarket" : trimmed
        request.resultTypes = [.pointOfInterest, .address]
        let center = coordinate ?? fallbackCoordinate
        request.region = MKCoordinateRegion(
            center: center,
            latitudinalMeters: 14_000,
            longitudinalMeters: 14_000
        )

        do {
            let response = try await MKLocalSearch(request: request).start()
            return response.mapItems.compactMap { item in
                guard let name = item.name else { return nil }
                let placemark = item.placemark
                let address = [
                    placemark.thoroughfare,
                    placemark.locality,
                    placemark.administrativeArea
                ]
                .compactMap { $0 }
                .joined(separator: ", ")
                let lat = placemark.coordinate.latitude
                let lon = placemark.coordinate.longitude
                return MarketPlace(
                    id: "\(name)-\(lat)-\(lon)",
                    name: name,
                    address: address.isEmpty ? "Grocery market" : address,
                    coordinate: placemark.coordinate
                )
            }
        } catch {
            return []
        }
    }
}
