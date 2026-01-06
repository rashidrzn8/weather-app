//
//  WeatherService.swift
//  WeatherDashboardTemplate
//
//  Created by girish lukka on 18/10/2025.
//

import Foundation

@MainActor
final class WeatherService {
    private let apiKey = "a39cc46e0897052165716aaf210db06e"

    func fetchWeather(lat: Double, lon: Double) async throws -> WeatherResponse {
        let urlString =
        "https://api.openweathermap.org/data/3.0/onecall?lat=\(lat)&lon=\(lon)&exclude=minutely,hourly,alerts&appid=\(apiKey)"

        guard let url = URL(string: urlString) else {
            throw WeatherMapError.invalidURL(urlString)
        }

        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await URLSession.shared.data(from: url)
        } catch {
            throw WeatherMapError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw WeatherMapError.invalidResponse(
                statusCode: (response as? HTTPURLResponse)?.statusCode ?? -1
            )
        }


        guard httpResponse.statusCode == 200 else {
            throw WeatherMapError.invalidResponse(statusCode: httpResponse.statusCode)
        }

        do {
            return try JSONDecoder().decode(WeatherResponse.self, from: data)
        } catch {
            throw WeatherMapError.decodingError(error)
        }
    }
}
