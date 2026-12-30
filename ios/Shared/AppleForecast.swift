import CoreLocation
import Foundation
import WeatherKit

/// Both targets consume the same metric columns. WeatherKit hours start at
/// their timestamp, unlike Open-Meteo's end-stamped precipitation columns.
enum AppleForecast {
  static func fetch(lat: Double, lon: Double) async throws -> Data {
    let service = WeatherService.shared
    let location = CLLocation(latitude: lat, longitude: lon)
    let now = Date()
    let (current, hours, days, minutes) = try await service.weather(
      for: location, including: .current,
      .hourly(
        startDate: now.addingTimeInterval(-48 * 3600),
        endDate: now.addingTimeInterval(10 * 86400)),
      .daily, .minute)
    guard let today = days.last(where: { $0.date <= now }),
      let first = hours.first, first.date <= now,
      let last = hours.last, last.date > now
    else { throw URLError(.cannotParseResponse) }

    // DayWeather.date is midnight at the requested location. Resolve the
    // date-line ambiguity using longitude, never the phone's time zone.
    let midnight = Int(today.date.timeIntervalSince1970)
    let solarOffset = lon * 240
    var offset = Int(((Double(midnight) + solarOffset) / 86400).rounded()) * 86400 - midnight
    if offset < -12 * 3600 { offset += 86400 }
    if offset > 14 * 3600 { offset -= 86400 }
    let conditions: [String: Any] = [
      "time": current.date.timeIntervalSince1970,
      "temperature_2m": current.temperature.converted(to: .celsius).value,
      "apparent_temperature": current.apparentTemperature.converted(to: .celsius).value,
      "weather_code": code(current.condition),
      "relative_humidity_2m": current.humidity * 100,
      "pressure_msl": current.pressure.converted(to: .hectopascals).value,
      "wind_speed_10m": current.wind.speed.converted(to: .kilometersPerHour).value,
      "wind_direction_10m": current.wind.direction.converted(to: .degrees).value,
      "wind_gusts_10m": (current.wind.gust ?? current.wind.speed).converted(to: .kilometersPerHour)
        .value,
      "precipitation": current.precipitationIntensity.converted(to: .metersPerSecond).value
        * 3_600_000,
    ]
    let hourly: [String: Any] = [
      "time": hours.map { $0.date.timeIntervalSince1970 },
      "temperature_2m": hours.map { $0.temperature.converted(to: .celsius).value },
      "apparent_temperature": hours.map { $0.apparentTemperature.converted(to: .celsius).value },
      "weather_code": hours.map { code($0.condition) },
      "precipitation_probability": hours.map { $0.precipitationChance * 100 },
      "precipitation": hours.map { $0.precipitationAmount.converted(to: .millimeters).value },
      "wind_speed_10m": hours.map { $0.wind.speed.converted(to: .kilometersPerHour).value },
      "uv_index": hours.map { $0.uvIndex.value },
      "visibility": hours.map { $0.visibility.converted(to: .meters).value },
      "dew_point_2m": hours.map { $0.dewPoint.converted(to: .celsius).value },
    ]
    let daily: [String: Any] = [
      "time": days.map { $0.date.timeIntervalSince1970 },
      "temperature_2m_max": days.map { $0.highTemperature.converted(to: .celsius).value },
      "temperature_2m_min": days.map { $0.lowTemperature.converted(to: .celsius).value },
      "weather_code": days.map { code($0.condition) },
      "precipitation_probability_max": days.map { $0.precipitationChance * 100 },
      "precipitation_sum": days.map { day -> Double in
        if #available(iOS 18, *) {
          return day.precipitationAmountByType.precipitation.converted(to: .millimeters).value
        }
        return day.precipitationAmount.converted(to: .millimeters).value
      },
      "uv_index_max": days.map { $0.uvIndex.value },
      "sunrise": days.map { $0.sun.sunrise?.timeIntervalSince1970 },
      "sunset": days.map { $0.sun.sunset?.timeIntervalSince1970 },
    ]
    let credit = try await service.attribution
    var body: [String: Any] = [
      "source": "weatherkit", "latitude": lat, "longitude": lon,
      "utc_offset_seconds": offset, "current": conditions, "hourly": hourly, "daily": daily,
      "legal": credit.legalPageURL.absoluteString,
      "mark": credit.combinedMarkLightURL.absoluteString,
      "issued": now.timeIntervalSince1970,
    ]
    if let minutes {
      let rows = Array(minutes)
      var times = [Double]()
      var amounts = [Double]()
      for end in stride(from: 15, through: rows.count, by: 15) {
        let block = rows[(end - 15)..<end]
        times.append(rows[end - 1].date.timeIntervalSince1970 + 60)
        amounts.append(
          block.reduce(0.0) {
            $0 + $1.precipitationIntensity.converted(to: .metersPerSecond).value * 60000
          })
      }
      body["minutely_15"] = ["time": times, "precipitation": amounts]
    }
    return try JSONSerialization.data(withJSONObject: body)
  }

  private static func code(_ condition: WeatherCondition) -> Int {
    switch condition {
    case .clear, .hot, .frigid: return 0
    case .mostlyClear: return 1
    case .partlyCloudy, .breezy, .windy: return 2
    case .mostlyCloudy, .cloudy: return 3
    case .blowingDust, .foggy, .haze, .smoky: return 45
    case .drizzle: return 51
    case .freezingDrizzle: return 56
    case .rain, .sunShowers: return 61
    case .heavyRain, .hurricane, .tropicalStorm: return 65
    case .freezingRain, .sleet, .wintryMix: return 66
    case .flurries, .sunFlurries, .snow: return 71
    case .blizzard, .blowingSnow, .heavySnow: return 75
    case .hail: return 96
    case .isolatedThunderstorms, .scatteredThunderstorms, .strongStorms, .thunderstorms: return 95
    @unknown default: return 3
    }
  }
}
