//
//  LocationManager.swift
//  WeatherDashboardTemplate
//
//  Created by girish lukka on 18/10/2025.
//

import Foundation
import CoreLocation
@preconcurrency import MapKit


@MainActor
final class LocationManager {
    
    private let geocoder = CLGeocoder()

        // This function takes "London" and returns 51.5074, -0.1278
    func geocodeAddress(_ address: String) async throws -> (name: String, lat: Double, lon: Double){
            // Use the modern async version of geocoding
            let geocoder = CLGeocoder()
            
            do {
                let placemarks = try await geocoder.geocodeAddressString(address)
                
                guard let placemark = placemarks.first,
                      let location = placemark.location else {
                    throw WeatherMapError.geocodingFailed(address)
                }
                
                // Extract location name (prefer locality, then administrativeArea, then country)
                let name = placemark.locality
                    ?? placemark.administrativeArea
                    ?? placemark.country
                    ?? address
                
                return (
                    name: name,
                    lat: location.coordinate.latitude,
                    lon: location.coordinate.longitude
                )
            } catch {
                throw WeatherMapError.geocodingFailed(address)
            }
        }
    
        func fetchTouristPOIs(for coordinate: CLLocationCoordinate2D) async throws -> [AnnotationModel] {
            let request = MKLocalSearch.Request()
            // The brief asks for tourist attractions specifically
            request.naturalLanguageQuery = "tourist attractions"
            // Center the search around the city coordinates
            request.region = MKCoordinateRegion(
                center: coordinate,
                latitudinalMeters: 5000,
                longitudinalMeters: 5000
            )
            
            let search = MKLocalSearch(request: request)
            let response = try await search.start()
            
            // Take only the top 5 as required, and map them to your AnnotationModel
            return response.mapItems.prefix(5).map { item in
                AnnotationModel(
                    name: item.name ?? "Unknown Attraction",
                    latitude: item.placemark.coordinate.latitude,
                    longitude: item.placemark.coordinate.longitude
                )
            }
        }

    func findPOIs(lat: Double, lon: Double, limit: Int = 5) async throws -> [AnnotationModel] {

        let coordinate = CLLocationCoordinate2D(latitude: lat, longitude: lon)

        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = "tourist attractions"
        request.region = MKCoordinateRegion(
            center: coordinate,
            latitudinalMeters: 5000,
            longitudinalMeters: 5000
        )

        let search = MKLocalSearch(request: request)
        let response = try await search.start()

        return response.mapItems
            .compactMap { item in
                guard let name = item.name else { return nil }

                return AnnotationModel(
                    name: name,
                    latitude: item.placemark.coordinate.latitude,
                    longitude: item.placemark.coordinate.longitude
                )
            }
            .prefix(limit)
            .map { $0 }
    }
}
