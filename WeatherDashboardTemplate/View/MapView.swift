//
//  MapView.swift
//  WeatherDashboardTemplate
//
//  Created by girish lukka on 18/10/2025.
//

import SwiftUI
import MapKit

struct MapView: View {
    @EnvironmentObject var vm: MainAppViewModel
    @State private var selectedPOI: AnnotationModel?

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.blue.opacity(0.7), .cyan.opacity(0.7)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Map(
                    coordinateRegion: $vm.mapRegion,
                    annotationItems: vm.pois
                ) { poi in
                    MapAnnotation(coordinate: poi.coordinate) {
                        VStack(spacing: 4) {

                            Button {
                                vm.focus(on: poi.coordinate, zoom: 500)
                                selectedPOI = poi
                            } label: {
                                Image(systemName: "mappin.circle.fill")
                                    .font(.title)
                                    .foregroundStyle(.red)
                                    .shadow(radius: 4)
                            }
                            .onLongPressGesture {
                                let query = poi.name.addingPercentEncoding(
                                    withAllowedCharacters: .urlQueryAllowed
                                ) ?? ""

                                if let url = URL(string: "https://www.google.com/search?q=\(query)") {
                                    UIApplication.shared.open(url)
                                }
                            }

                            Text(poi.name)
                                .font(.caption2)
                                .padding(4)
                                .background(.white.opacity(0.75))
                                .clipShape(RoundedRectangle(cornerRadius: 4))
                        }
                    }
                }

                .frame(height: 350)
                .cornerRadius(15)
                .padding()

                VStack(alignment: .center, spacing: 8) {
                    Text("Top Tourist Attractions in \(vm.activePlaceName)")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal)

                    ScrollView {
                        LazyVStack(spacing: 10) {
                            ForEach(vm.pois) { poi in
                                POIRow(poi: poi, isSelected: selectedPOI?.id == poi.id)
                                    .onTapGesture {
                                        selectedPOI = poi
                                        vm.focus(on: poi.coordinate)
                                    }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(12)
                .padding(.horizontal)
            }
        }
        .onAppear {
            Task {
                guard let current = vm.weatherResponse else { return }
                let coordinate = CLLocationCoordinate2D(latitude: current.lat, longitude: current.lon)

                if vm.pois.isEmpty {
                    do {
                        let fetchedPOIs = try await vm.locationManager.fetchTouristPOIs(for: coordinate)
                        vm.pois = fetchedPOIs
                    } catch {
                        print("Failed to fetch POIs:", error)
                    }
                }
            }
        }
    }
}

struct POIRow: View {
    let poi: AnnotationModel
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "mappin.and.ellipse")
                .foregroundColor(.red)

            Text(poi.name)
                .font(.subheadline)
                .fontWeight(.medium)

            Spacer()

            if isSelected {
                Image(systemName: "checkmark")
                    .foregroundColor(.blue)
            }
        }
        .padding()
        .background(
            isSelected ? Color.blue.opacity(0.15) : Color.clear,
            in: RoundedRectangle(cornerRadius: 12)
        )
    }
}

extension AnnotationModel {
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
