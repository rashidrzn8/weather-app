//
//  WeatherService.swift
//  WeatherDashboardTemplate
//
//  Created by girish lukka on 18/10/2025.
//

import SwiftUI
import SwiftData

struct NavBarView: View {
    @EnvironmentObject var vm: MainAppViewModel
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.blue.opacity(0.7), .cyan.opacity(0.7)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Text("Change Location")
                        .font(.title3)
                        .foregroundColor(.black)
                    
                    TextField("Enter location", text: $vm.query)
                        .textFieldStyle(.plain)
                        .padding(8)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10))
                        .submitLabel(.search)
                        .focused($isSearchFocused)
                        .onSubmit {
                            Task {
                                try await vm.submitQuery()
                            }
                        }

                    Button {
                        Task {
                            try await vm.submitQuery()
                        }
                    } label: {
                        Image(systemName: "magnifyingglass")
                            .font(.title2)
                            .foregroundColor(.blue)
                    }
                }
                .padding()
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 15))
                .padding(.horizontal)
                .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 2)

                TabView(selection: $vm.selectedTab) {
                    CurrentWeatherView()
                        .tabItem { Label("Now", systemImage: "sun.max.fill") }
                        .tag(0)

                    ForecastView()
                        .tabItem { Label("Forecast", systemImage: "calendar") }
                        .tag(1)

                    MapView()
                        .tabItem { Label("Map", systemImage: "map") }
                        .tag(2)

                    VisitedPlacesView()
                        .tabItem { Label("Saved", systemImage: "globe") }
                        .tag(3)
                }
                .accentColor(.blue)
            }
            
            if vm.isLoading {
                ProgressView("Loading…")
                    .padding()
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                    .shadow(radius: 5)
            }
        }
        .alert("Alert",
               isPresented: Binding(
                   get: { vm.appError != nil },
                   set: { _ in vm.appError = nil }
               )
        ) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(vm.alertMessage ?? vm.appError?.localizedDescription ?? "")
        }
    }
}

#Preview {
    let vm = MainAppViewModel(context: ModelContext(ModelContainer.preview))
    NavBarView()
        .environmentObject(vm)
}
