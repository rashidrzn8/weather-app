//
//  WeatherService.swift
//  WeatherDashboardTemplate
//
//  Created by girish lukka on 18/10/2025.
//

import SwiftUI

import SwiftUI

struct CurrentWeatherView: View {
    @EnvironmentObject var vm: MainAppViewModel

    var body: some View {
        ZStack {

            // Background
            LinearGradient(
                colors: [.blue.opacity(0.7), .cyan.opacity(0.7)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            if let current = vm.weatherResponse?.current {

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 28) {

                        // Location
                        Text(vm.activePlaceName)
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .padding(.top, 20)

                        //  Weather Icon & Description
                        VStack(spacing: 8) {
                            if let icon = current.weather.first?.icon {
                                AsyncImage(
                                    url: URL(string: "https://openweathermap.org/img/wn/\(icon)@4x.png")
                                ) { image in
                                    image.resizable().scaledToFit()
                                } placeholder: {
                                    ProgressView()
                                }
                                .frame(width: 140, height: 140)
                            }

                            Text(current.weather.first?.description.capitalized ?? "")
                                .font(.title3)
                                .foregroundColor(.white.opacity(0.9))
                        }

                        // Temperature
                        VStack(spacing: 6) {
                            Text("\(current.temp?.kelvinToCelsius ?? 0)°")
                                .font(.system(size: 72, weight: .bold))
                                .foregroundColor(.white)

                            Text("Feels like \(current.feelsLike?.kelvinToCelsius ?? 0)°")
                                .font(.headline)
                                .foregroundColor(.white.opacity(0.8))
                        }

                        //  Weather Metrics Grid
                        LazyVGrid(
                            columns: Array(repeating: GridItem(.flexible()), count: 3),
                            spacing: 16
                        ) {
                            WeatherInfoItem(title: "Humidity", value: "\(current.humidity ?? 0)%")
                            WeatherInfoItem(title: "Wind", value: "\(Int(current.windSpeed ?? 0)) m/s")
                            WeatherInfoItem(title: "Pressure", value: "\(current.pressure ?? 0) hPa")
                            WeatherInfoItem(title: "Clouds", value: "\(current.clouds ?? 0)%")
                            WeatherInfoItem(title: "Visibility", value: "\(current.visibility ?? 0 / 1000) km")
                            WeatherInfoItem(title: "UV Index", value: String(format: "%.1f", current.uvi))
                        }
                        .padding()
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))

                    
                        HStack(spacing: 40) {
                            SunInfoView(
                                title: "Sunrise",
                                time: current.sunrise
                            )
                            SunInfoView(
                                title: "Sunset",
                                time: current.sunset
                            )
                        }

                        //  Weather Advice
                        Text(summaryText)
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding()
                            .background(
                                WeatherAdviceCategory
                                    .from(
                                        temp: avgTemp,
                                        description: current.weather.first?.description ?? ""
                                    )
                                    .color
                                    .opacity(0.25),
                                in: RoundedRectangle(cornerRadius: 18)
                            )
                    }
                    .padding()
                }

            } else {
                VStack(spacing: 12) {
                    ProgressView().tint(.white)
                    Text("Loading weather…")
                        .foregroundColor(.white.opacity(0.8))
                }
            }
        }
    }



private var avgTemp: Double {
        guard let today = vm.weatherResponse?.daily.first else { return 0 }
        return (today.temp.min + today.temp.max) / 2
    }

private var summaryText: String {
        guard
            let today = vm.weatherResponse?.daily.first,
            let description = today.weather.first?.description
        else {
            return "Weather information unavailable"
        }

        let category = WeatherAdviceCategory.from(
            temp: Double(avgTemp.kelvinToCelsius),
            description: description
        )

        return category.adviceText
    }
}

struct WeatherInfoItem: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))

            Text(value)
                .font(.headline)
                .foregroundColor(.white)
        }
    }
}


struct SunInfoView: View {
    let title: String
    let time: Int?

    var body: some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))

            Text(time?.toTimeString ?? "--")
                .font(.headline)
                .foregroundColor(.white)
        }
    }
}

extension Int {
    var toTimeString: String {
        let date = Date(timeIntervalSince1970: TimeInterval(self))
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

