import Foundation

struct WeatherSnapshot: Codable, Hashable {
    var place: String
    var temperature: Int
    var high: Int
    var low: Int
    var code: Int

    static let sample = WeatherSnapshot(place: "Toronto", temperature: 3, high: 5, low: -1, code: 61)

    var mood: (phrase: String, symbol: String, suggestion: String) {
        switch code {
        case 0: return ("clear & bright", "sun.max", "open the blinds, let it in")
        case 1, 2: return ("soft sun", "cloud.sun", "a good day for a slow walk")
        case 3: return ("quiet clouds", "cloud", "light a candle anyway")
        case 45, 48: return ("misty", "cloud.fog", "warm socks & old films")
        case 51...57: return ("gentle drizzle", "cloud.drizzle", "tea and a long chapter")
        case 61...67, 80...82: return ("soft rain", "cloud.rain", "tea and a long chapter")
        case 71...77, 85, 86: return ("snowfall", "cloud.snow", "hot cocoa weather")
        case 95...99: return ("stormy", "cloud.bolt.rain", "blankets and lamplight")
        default: return ("changeable", "cloud.sun", "layers and a scarf")
        }
    }
}

/// Free forecast from Open-Meteo (no API key). Falls back to the last good value.
enum WeatherService {
    static func fetch(_ place: Place) async -> WeatherSnapshot {
        var comps = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
        comps.queryItems = [
            URLQueryItem(name: "latitude", value: String(place.latitude)),
            URLQueryItem(name: "longitude", value: String(place.longitude)),
            URLQueryItem(name: "current", value: "temperature_2m,weather_code"),
            URLQueryItem(name: "daily", value: "temperature_2m_max,temperature_2m_min"),
            URLQueryItem(name: "forecast_days", value: "1"),
            URLQueryItem(name: "timezone", value: "auto"),
        ]
        do {
            let (data, _) = try await URLSession.shared.data(from: comps.url!)
            let r = try JSONDecoder().decode(Response.self, from: data)
            let snap = WeatherSnapshot(
                place: place.name,
                temperature: Int(r.current.temperature_2m.rounded()),
                high: Int((r.daily.temperature_2m_max.first ?? r.current.temperature_2m).rounded()),
                low: Int((r.daily.temperature_2m_min.first ?? r.current.temperature_2m).rounded()),
                code: r.current.weather_code)
            if let data = try? JSONEncoder().encode(snap) {
                MoodStore.defaults.set(data, forKey: "lastWeather")
            }
            return snap
        } catch {
            if let data = MoodStore.defaults.data(forKey: "lastWeather"),
               let snap = try? JSONDecoder().decode(WeatherSnapshot.self, from: data) {
                return snap
            }
            return .sample
        }
    }

    /// Looks a city up by name with Open-Meteo's geocoder.
    static func search(_ name: String) async -> Place? {
        var comps = URLComponents(string: "https://geocoding-api.open-meteo.com/v1/search")!
        comps.queryItems = [URLQueryItem(name: "name", value: name), URLQueryItem(name: "count", value: "1")]
        guard let (data, _) = try? await URLSession.shared.data(from: comps.url!),
              let r = try? JSONDecoder().decode(GeoResponse.self, from: data),
              let hit = r.results?.first else { return nil }
        return Place(name: hit.name, latitude: hit.latitude, longitude: hit.longitude)
    }

    private struct Response: Decodable {
        struct Current: Decodable { let temperature_2m: Double; let weather_code: Int }
        struct Daily: Decodable { let temperature_2m_max: [Double]; let temperature_2m_min: [Double] }
        let current: Current
        let daily: Daily
    }

    private struct GeoResponse: Decodable {
        struct Hit: Decodable { let name: String; let latitude: Double; let longitude: Double }
        let results: [Hit]?
    }
}
