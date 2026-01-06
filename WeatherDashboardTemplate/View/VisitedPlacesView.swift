//
// VisitedPlacesView.swift
// WeatherDashboardTemplate
//
// Created by girish lukka on 18/10/2025.
//

import SwiftUI
import SwiftData

struct VisitedPlacesView: View {
    @EnvironmentObject var vm: MainAppViewModel
    @State private var showConfirmation = false
    @State private var selectedPlace: Place?
    @State private var showWebAlert = false
    @State private var webPlace: Place?
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.blue.opacity(0.7), .cyan.opacity(0.7)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack {
                Text("Stored Places")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.top)
                
                if vm.visited.isEmpty {
                    Spacer()
                    Text("No saved places yet")
                        .foregroundColor(.white.opacity(0.8))
                        .font(.body)
                    Spacer()
                } else {
                    List {
                        ForEach(vm.visited) { place in
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(place.name)
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                    
                                    Text("Lat: \(place.latitude, specifier: "%.4f"), Lon: \(place.longitude, specifier: "%.4f")")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    
                                    Text("Last visited: \(formatDate(place.lastUsedAt))")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.secondary)
                                    .font(.caption)
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                selectedPlace = place
                                showConfirmation = true
                            }
                            .onLongPressGesture {
                                webPlace = place
                                showWebAlert = true
                            }
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                vm.delete(place: vm.visited[index])
                            }
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .alert("Load Location", isPresented: $showConfirmation) {
                Button("Cancel", role: .cancel) {
                    selectedPlace = nil
                }
                Button("Load") {
                    if let place = selectedPlace {
                        Task {
                            try await vm.loadLocation(fromPlace: place)
                            vm.isLoading = false
                            vm.selectedTab = 0
                        }
                    }
                    selectedPlace = nil
                }
            } message: {
                if let place = selectedPlace {
                    Text("Load weather data for \(place.name)?")
                }
            }
            .alert("Open in Browser", isPresented: $showWebAlert) {
                Button("Cancel", role: .cancel) {
                    webPlace = nil
                }
                Button("Search") {
                    if let place = webPlace {
                        let query = place.name.addingPercentEncoding(
                            withAllowedCharacters: .urlQueryAllowed
                        ) ?? ""
                        if let url = URL(string: "https://www.google.com/search?q=\(query)") {
                            UIApplication.shared.open(url)
                        }
                    }
                    webPlace = nil
                }
            } message: {
                if let place = webPlace {
                    Text("Search \"\(place.name)\" on Google?")
                }
            }
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

#Preview {
    let vm = MainAppViewModel(context: ModelContext(ModelContainer.preview))
    VisitedPlacesView()
        .environmentObject(vm)
}
