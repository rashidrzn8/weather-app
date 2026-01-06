import Foundation
extension Optional where Wrapped == Double {
    var kelvinToCelsius: Int {
        Int((self ?? 0) - 273.15)
    }
}

