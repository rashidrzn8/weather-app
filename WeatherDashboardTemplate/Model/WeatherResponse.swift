//
//  WeatherResponse.swift
//  WeatherDashboardTemplate
//
//  Created by girish lukka on 18/10/2025.
//

//import Foundation
//
//// MARK: - Root Object
//struct WeatherResponse: Codable, Identifiable {
//    // We can use the 'lat' or 'dt' as a unique ID for SwiftUI lists
//    var id: Int { Int(lat + lon) }
//    
//    let lat, lon: Double
//    let timezone: String
//    let current: Current?
//    let daily: [Daily]
//}
//
//// MARK: - Current Weather
//struct Current: Codable {
//    let dt: Int?
//    let sunrise, sunset: Int?
//    let temp, feelsLike: Double?
//    let pressure, humidity: Int?
//    let uvi: Double
//    let clouds, visibility: Int?
//    let windSpeed: Double?
//    let weather: [WeatherDetail]
//
//    enum CodingKeys: String, CodingKey {
//        case dt, sunrise, sunset, temp, pressure, humidity, uvi, clouds, visibility, weather
//        case feelsLike = "feels_like"
//        case windSpeed = "wind_speed"
//    }
//}
//
//// MARK: - Daily Forecast
//struct Daily: Codable, Identifiable {
//    var id: Int { dt } // Unique ID for Lists
//    let dt: Int
//    let summary: String?
//    let temp: Temp
//    let weather: [WeatherDetail]
//    
//    // Add other fields (humidity, wind, etc.) if you need them for the dashboard
//}
//
//struct Temp: Codable {
//    let day, min, max, night, eve, morn: Double
//}
//
//// MARK: - Weather Condition (Shared)
//struct WeatherDetail: Codable {
//    let id: Int
//    let main, description, icon: String
//}


//
//  WeatherResponse.swift
//  WeatherDashboardTemplate
//
//  Created by girish lukka on 18/10/2025.
//
//
import Foundation

// MARK: - Root Object
struct WeatherResponse: Codable, Identifiable {
    // We can use the 'lat' or 'dt' as a unique ID for SwiftUI lists
    var id: Int { Int(lat + lon) }
    
    let lat, lon: Double
    let timezone: String
    let current: Current?
    let daily: [Daily]
}

// MARK: - Current Weather
struct Current: Codable {
    let dt: Int?
    let sunrise, sunset: Int?
    let temp : Double?
    let feelsLike: Double?
    let pressure, humidity: Int?
    let uvi: Double
    let clouds, visibility: Int?
    let windSpeed: Double?
    let weather: [WeatherDetail]

    enum CodingKeys: String, CodingKey {
        case dt, sunrise, sunset, temp, pressure, humidity, uvi, clouds, visibility, weather
        case feelsLike = "feels_like"
        case windSpeed = "wind_speed"
    }
}

// MARK: - Daily Forecast
struct Daily: Codable, Identifiable, Equatable {
    var id: Int { dt }
    let dt: Int
    let summary: String?
    let temp: Temp
    let feelsLike: DailyFeelsLike?
    let weather: [WeatherDetail]
    
    enum CodingKeys: String, CodingKey {
        case dt, summary, temp, weather
        case feelsLike = "feels_like"
    }

    static func == (lhs: Daily, rhs: Daily) -> Bool {
        lhs.dt == rhs.dt
    }
}

struct Temp: Codable ,Equatable{
    let day, min, max, night, eve, morn: Double
}

// MARK: - Weather Condition (Shared)
struct WeatherDetail: Codable ,Equatable{
    let id: Int
    let main, description, icon: String
}
struct DailyFeelsLike: Codable, Equatable {
    let day, night, eve, morn: Double
}
