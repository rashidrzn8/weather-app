//
//  WeatherService.swift
//  WeatherDashboardTemplate
//
//  Created by girish lukka on 18/10/2025.
//

import SwiftUI
import SwiftData
import CoreLocation
import MapKit

@MainActor
final class MainAppViewModel: ObservableObject {
    @Published var query = ""
    @Published var currentWeather: Current?
    @Published var forecast: [Current] = []
    @Published var pois: [AnnotationModel] = []
    @Published var mapRegion = MKCoordinateRegion()
    @Published var visited: [Place] = []
    @Published var isLoading = false
    @Published var appError: WeatherMapError?
    @Published var activePlaceName: String = ""
    private let defaultPlaceName = "London"
    @Published var selectedTab: Int = 0
    @Published var weatherResponse: WeatherResponse?
    @Published var alertMessage: String?

    /// Create and use a WeatherService model (class) to manage fetching and decoding weather data
    private let weatherService = WeatherService()

    /// Create and use a LocationManager model (class) to manage address conversion and tourist places
    let locationManager = LocationManager()

    /// Use a context to manage database operations
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context

        // Initialize the ModelContext and attempt to fetch previously visited places from SwiftData, sorted by most recent use.
        // Fetch all previously visited places from the database
        // Sort by most recently used first (descending order)
        // Otherwise, load the most recently used place.
        // Corrected FetchDescriptor to include sorting by 'lastUsedAt' in reverse order.
        if let results = try? context.fetch(
            FetchDescriptor<Place>(sortBy: [SortDescriptor(\Place.lastUsedAt, order: .reverse)])
        ) {
            self.visited = results
        }

        // First launch scenario: no visited places exist yet
        if visited.isEmpty {
            Task {
                // load london as default starting location
              try  await loadDefaultLocation()
            }
        } else if let mostRecent = visited.first {
            // Otherwise, load most recently used place
            Task {
              try  await loadLocation(fromPlace: mostRecent)
            }
        }
    }


    
    
    func submitQuery() async throws {
        isLoading = true
        let city = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !city.isEmpty else {
            showAlert(message: "Please enter a valid location name", isError: true)
            try  await revertToDefaultWithAlert(message: "Please enter valid")
            return
        }
        Task {
            do {
                try await loadLocation(byName: city)
                isLoading = true
                showAlert(message: "location '\(city)' is saved", isError: false)
                query = ""
            } catch {
                isLoading = false
                query = ""
                // Requirement: Revert to London on error
                showAlert(message: "Unable to find location '\(city)'. Please try again.", isError: true)
               try await revertToDefaultWithAlert(message: "Please enter valid")
            }
        }
    }
    
    
    func loadDefaultLocation() async throws {
        isLoading = true
        defer { isLoading = false }

        do {
            // Hardcoded coordinates for London (or default place)
            // Check if London already exists in database
            if let londonPlace = visited.first(where: { $0.name.lowercased() == defaultPlaceName.lowercased() }) {
               try await loadLocation(fromPlace: londonPlace)
                return
            }
            // Geocode London to get exact coordinates and full location info
            let londonPlace = try await locationManager.geocodeAddress(defaultPlaceName)
            
            // Fetch weather data
            let weather = try await weatherService.fetchWeather(
                lat: londonPlace.lat,
                lon: londonPlace.lon
            )
            print(weather)
            self.weatherResponse = weather
            
            // Fetch POIs
            let coordinate = CLLocationCoordinate2D(latitude: londonPlace.lat, longitude: londonPlace.lon)
            let fetchedPOIs = try await locationManager.fetchTouristPOIs(for: coordinate)
            self.pois = fetchedPOIs
            
            // Create and save London as a Place
            let place = Place(name: londonPlace.name, latitude: londonPlace.lat, longitude: londonPlace.lon)
            place.lastUsedAt = .now
            context.insert(place)
            try context.save()
            
            // Add to visited array
            visited.insert(place, at: 0)
            
            // Update UI
            self.activePlaceName = londonPlace.name
            focus(on: coordinate)

        } catch {
            isLoading = false
            appError = .networkError(error)
            showAlert(message: "Failed to load default location: \(error.localizedDescription)", isError: true)
            throw appError ?? error
        }
    }
    
    

//    func search() async throws {
//        // If the query is not empty, calls `select(placeNamed:)` with the current query string.
//    }

    /// Validate weather before saving a new place; create POI children once.
    func loadLocation(byName name: String) async throws {
        // Sets loading state, then attempts to load data for the given place name.
        isLoading = true
        // 1. Checks if the place is already in `visited` and, if so, loads all data for the existing `Place` object, updates its `lastUsedAt`, and saves the context.
        do {
            if let existingPlace = visited.first(where: { $0.name.lowercased() == name.lowercased() }) {
                // Use cached data from the existing Place object
               try await loadLocation(fromPlace: existingPlace)
                return
            }
            // 2. Otherwise, geocodes the fresh place name using `locationManager`.
            let newPlaceData = try await locationManager.geocodeAddress(name)
            
            // 2. Fetch weather data (fail-fast check)
            let weather = try await weatherService.fetchWeather(
                lat: newPlaceData.lat,
                lon: newPlaceData.lon
            )
            self.weatherResponse = weather
            
            // 3. Fetch Points of Interest
            let coordinate = CLLocationCoordinate2D(latitude: newPlaceData.lat, longitude: newPlaceData.lon)
            let fetchedPOIs = try await locationManager.fetchTouristPOIs(for: coordinate)
            self.pois = fetchedPOIs
            
            // 4. Create new Place object and save to database
            let newPlace = Place(name: newPlaceData.name, latitude: newPlaceData.lat, longitude: newPlaceData.lon)
            newPlace.lastUsedAt = .now
            context.insert(newPlace)
            try context.save()
            
            // 5. Add to visited array at the top
            visited.insert(newPlace, at: 0)
            
            // 6. Update UI
            self.activePlaceName = newPlaceData.name
            focus(on: coordinate)
            // 7. If any step fails, logs the error and reverts to the default location with an alert.
        }
        catch{
            isLoading = false
            // Propagate error to caller and also store it locally
            try await revertToDefaultWithAlert(message: "the given name is not valid")
            appError = .networkError(error)
            throw appError ?? error
            }
    }

    func loadLocation(fromPlace place: Place) async throws{
        // Sets loading state, then attempts to load all data for an existing `Place` object.
        isLoading  = true
        
        do {
            // Mark this place as most recently used (updates sort order)
            place.lastUsedAt = .now
            try context.save()
            
            // Always fetch fresh weather data (weather changes constantly)
            let weather = try await weatherService.fetchWeather(lat: place.latitude, lon: place.longitude)
            self.weatherResponse = weather
            
            // Only fetch POIs if we don't already have them loaded
            // (Performance optimization - POIs rarely change)
            // 3. Load POIs from database or fetch if not available
            let coordinate = CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude)
            let fetchedPOIs = try await locationManager.fetchTouristPOIs(for: coordinate)
            self.pois = fetchedPOIs
            
            // 4. Update UI state
            self.activePlaceName = place.name
            focus(on: coordinate)
            
            // 5. Ensure place is at top of visited list
            if let index = visited.firstIndex(where: { $0.id == place.id }), index != 0 {
                let movedPlace = visited.remove(at: index)
                visited.insert(movedPlace, at: 0)
            }
            
            showAlert(message: "location '\(place.name)' is loaded from DB", isError: false)
            
            
        } catch {
            isLoading = false
            showAlert(message: "Unable to load location '\(place.name)'. Please try again.", isError: true)
            appError = .networkError(error)
            throw appError ?? error
        }
    }

    private func revertToDefaultWithAlert(message: String) async throws {
        // Set the error which will trigger an alert in the UI
//        appError = .missingData(message: message)
        // Fall back to safe default location
       try await loadDefaultLocation()
    }

    func focus(on coordinate: CLLocationCoordinate2D, zoom: Double? = nil) {
        withAnimation(.easeInOut) {
            let radiusInMeters = zoom ?? 500.0
            let metersPerDegree = 111000.0 // Approximately 111km per degree at equator
            let delta = radiusInMeters / metersPerDegree
            
            mapRegion = MKCoordinateRegion(
                center: coordinate,
                span: MKCoordinateSpan(
                    latitudeDelta: delta,
                    longitudeDelta: delta
                )
            )
        }
    }

    private func loadAll(for place: Place) async throws {
        // Sets `activePlaceName` and prints a loading message.
        // Always refreshes weather data from the API.
        // Checks if the `Place` object has existing annotations (POIs).
        // If annotations are empty, fetches new POIs via `MKLocalSearch`, converts them to `AnnotationModel`s, adds them to the `Place`, saves the context, and sets `self.pois`.
        // If annotations exist, uses the cached list for `self.pois`.
        // Calls `focus(on:zoom:)` to update the map view.
        // Ensures the place is at the top of the `visited` list (if not already).
    }

    func delete(place: Place) {
        // Remove from SwiftData database
        // Remove from SwiftData database
        context.delete(place)
        
        // Remove from local array to update UI immediately
        visited.removeAll { $0.id == place.id }
        
        // Persist changes to disk
        do {
            try context.save()
            
            // If we deleted the currently active place, load the most recent one or default
            if activePlaceName == place.name {
                if let nextPlace = visited.first {
                    Task {
                      try  await loadLocation(fromPlace: nextPlace)
                    }
                } else {
                    Task {
                       try await loadDefaultLocation()
                    }
                }
            }
        }catch {
            showAlert(message: "Failed to delete location '\(place.name)'", isError: true)
            appError = .networkError(error)
        }
    }
    
    private func showAlert(message: String, isError: Bool) {
        alertMessage = message
        if isError {
            appError = .customError(message: message)
        } else {
            // For success messages, use a special error type or trigger alert
            appError = .successMessage(message: message)
        }
        isLoading = false
    }

    
}
