//
//  WeatherService.swift
//  WeatherDashboardTemplate
//
//  Created by girish lukka on 18/10/2025.
//

import SwiftUI
import Charts

struct ForecastView: View {
    @EnvironmentObject var vm: MainAppViewModel

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.blue.opacity(0.7), .cyan.opacity(0.7)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            if let daily = vm.weatherResponse?.daily {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading,spacing: 20) {
                        Text("8-Day Forecast - \(vm.activePlaceName)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding()
                        Text("Daily highs and lows")

                        TemperatureChart(daily: Array(daily.prefix(8)))
                            .frame(height: 240)
                            .padding()
                            .background(.ultraThinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .padding(.horizontal)

                        VStack(spacing: 12) {
                            ForEach(daily.prefix(8)) { day in
                                ForecastRow(day: day)
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.vertical)
                }
            } else {
                ContentUnavailableView(
                    "No Forecast Data",
                    systemImage: "cloud.sun",
                    description: Text("Weather data is currently unavailable")
                )
            }
        }
    }
}

struct TemperatureChart: View {
    let daily: [Daily]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Temperature Overview")
                .font(.headline)
                .foregroundColor(.white)

            Chart {
                ForEach(daily) { day in
                    BarMark(
                        x: .value("Day", day.dt.toShortDate),
                        y: .value("Temp", day.temp.min.kelvinToCelsius)
                    )
                    .foregroundStyle(.blue)
                    .position(by: .value("Type", "Min"))
                    
                    BarMark(
                        x: .value("Day", day.dt.toShortDate),
                        y: .value("Temp", day.temp.max.kelvinToCelsius)
                    )
                    .foregroundStyle(.red)
                    .position(by: .value("Type", "Max"))
                }
            }
            .chartYAxisLabel("°C", position: .leading)
            .chartXAxis {
                AxisMarks(values: .automatic) { _ in
                    AxisValueLabel()
                }
            }
        }
    }
}

struct ForecastRow: View {
    let day: Daily

    var body: some View {
        HStack(spacing: 16) {
            
            VStack(alignment: .leading, spacing: 6) {
                Text(DateFormatterUtils.formattedDateWithWeekdayAndDay(from: TimeInterval(day.dt)))
                    .font(.headline)
                    .foregroundColor(.white)
                
                Text(day.weather.first?.description.capitalized ?? "")
                    .foregroundColor(.white.opacity(0.9))
                    .font(.subheadline)
                Text(day.summary ?? "")
                
                HStack(spacing: 12) {
                    Label(
                        "\(day.temp.min.kelvinToCelsius)°",
                        systemImage: "arrow.down"
                    )
                    .foregroundColor(.blue)
                    
                    Label(
                        "\(day.temp.max.kelvinToCelsius)°",
                        systemImage: "arrow.up"
                    )
                    .foregroundColor(.red)
                }
                .font(.caption)
                .fontWeight(.medium)
            }
            
            Spacer()
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

extension Double {
    var kelvinToCelsius: Int {
        Int(self - 273.15)
    }
}
