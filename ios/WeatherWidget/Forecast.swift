import Foundation
import SwiftUI

/// Dynamic presenter keys need the same language as the SwiftUI labels,
/// including when the user overrides the device language inside Flutter.
struct WidgetLanguage {
  let locale: Locale
  private let bundle: Bundle

  init(_ choice: String? = nil) {
    let language: String
    switch choice {
    case "zh": language = "zh-Hans"
    case "en": language = "en"
    default: language = Bundle.main.preferredLocalizations.first ?? "en"
    }
    locale = Locale(identifier: language)
    bundle = Bundle.main.url(forResource: language, withExtension: "lproj")
      .flatMap(Bundle.init(url:)) ?? .main
  }

  func text(_ key: String) -> String {
    bundle.localizedString(forKey: key, value: nil, table: nil)
  }
}

/// Which place and units the app last asked the widgets to show.
struct WidgetConfig {
  let name: String
  let lat: Double
  let lon: Double
  let fahrenheit: Bool
  let clock: String
  var presenter = "nori"
  var language = WidgetLanguage()

  private static var saved: [String: Any]? {
    UserDefaults(suiteName: SharedStore.group)?.dictionary(forKey: SharedStore.configKey)
  }

  /// The app can set a language before a city has been selected.
  static var savedLanguage: WidgetLanguage {
    WidgetLanguage(saved?["language"] as? String)
  }

  static func load() -> WidgetConfig? {
    guard
      let saved,
      let name = saved["name"] as? String,
      let lat = saved["lat"] as? Double,
      let lon = saved["lon"] as? Double
    else { return nil }
    let language = WidgetLanguage(saved["language"] as? String)
    return WidgetConfig(
      name: name.isEmpty ? language.text("My location") : name, lat: lat, lon: lon,
      fahrenheit: saved["fahrenheit"] as? Bool ?? false,
      clock: saved["clock"] as? String ?? "system",
      presenter: saved["presenter"] as? String ?? "nori", language: language)
  }

  /// One short line in the presenter's own words.
  func line(for now: Snapshot, in zone: TimeZone) -> String {
    let text = language.text("say.\(presenter).\(now.topic)")
    guard let next = now.nextWet else { return text }
    return text.replacingOccurrences(of: "%@", with: hour(next.date, in: zone, inText: true))
  }

  func temp(_ celsius: Double) -> String {
    let value = Int((fahrenheit ? celsius * 9 / 5 + 32 : celsius).rounded())
    return "\(value)°"
  }

  /// "14" or "2 PM", on the place's own clock.
  func hour(_ date: Date, in zone: TimeZone, inText: Bool = false) -> String {
    let formatter = DateFormatter()
    formatter.timeZone = zone
    let system24 = [.zeroToTwentyThree, .oneToTwentyFour].contains(Locale.current.hourCycle)
    let use24 = clock == "h24" || (clock == "system" && system24)
    let chinese = language.locale.language.languageCode == "zh"
    formatter.locale = Locale(identifier: chinese ? "zh_Hans_CN" : "en_US_POSIX")
    formatter.dateFormat = use24 ? "HH" : (chinese ? "ah点" : "h a")
    let text = formatter.string(from: date)
    // A bare "18" needs its minutes inside a sentence.
    return inText && text.allSatisfy(\.isNumber) ? "\(text):00" : text
  }
}

/// The slice of Open-Meteo's reply that fits in a widget.
struct Reply: Codable {
  struct Current: Codable {
    let time: Double
    let temperature_2m: Double?
    let weather_code: Int?
  }
  struct Hourly: Codable {
    let time: [Double]
    let temperature_2m: [Double?]
    let weather_code: [Int?]
    let precipitation_probability: [Double?]
  }
  struct Daily: Codable {
    let time: [Double]
    let temperature_2m_max: [Double?]
    let temperature_2m_min: [Double?]
    let sunrise: [Double?]
    let sunset: [Double?]
  }

  let source: String?
  let latitude: Double?
  let longitude: Double?
  let issued: Double?
  let legal: URL?
  let utc_offset_seconds: Int
  let current: Current?
  let hourly: Hourly
  let daily: Daily

  static func fetch(_ config: WidgetConfig) async throws -> Reply {
    let decoder = JSONDecoder()
    let now = Date()
    if let data = UserDefaults(suiteName: SharedStore.group)?.data(forKey: SharedStore.appForecastKey),
      let shared = try? decoder.decode(Reply.self, from: data),
      shared.latitude == config.lat, shared.longitude == config.lon,
      let issued = shared.issued, (0..<900).contains(now.timeIntervalSince1970 - issued),
      shared.snapshot(at: now) != nil
    {
      return shared
    }
    do {
      let data = try await AppleForecast.fetch(lat: config.lat, lon: config.lon)
      let reply = try decoder.decode(Reply.self, from: data)
      if reply.snapshot(at: now) != nil { return reply }
    } catch {
      // An offline or unauthorized WeatherKit request can still use Open-Meteo.
    }
    var url = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
    url.queryItems = [
      .init(name: "latitude", value: String(format: "%.2f", config.lat)),
      .init(name: "longitude", value: String(format: "%.2f", config.lon)),
      .init(name: "timezone", value: "auto"),
      .init(name: "timeformat", value: "unixtime"),
      .init(name: "forecast_days", value: "3"),
      .init(name: "current", value: "temperature_2m,weather_code"),
      .init(name: "hourly", value: "temperature_2m,weather_code,precipitation_probability"),
      .init(name: "daily", value: "temperature_2m_max,temperature_2m_min,sunrise,sunset"),
    ]
    var request = URLRequest(url: url.url!)
    request.timeoutInterval = 15
    let (data, response) = try await URLSession.shared.data(for: request)
    guard (response as? HTTPURLResponse)?.statusCode == 200 else {
      throw URLError(.badServerResponse)
    }
    return try JSONDecoder().decode(Reply.self, from: data)
  }

  /// The last good reply, for when the network is not there.
  struct Cached: Codable {
    let lat: Double
    let lon: Double
    let reply: Reply
  }

  static func cached(for config: WidgetConfig) -> Reply? {
    guard
      let data = UserDefaults(suiteName: SharedStore.group)?.data(forKey: SharedStore.replyKey),
      let saved = try? JSONDecoder().decode(Cached.self, from: data),
      saved.lat == config.lat, saved.lon == config.lon
    else { return nil }
    return saved.reply
  }

  func save(for config: WidgetConfig) {
    let cached = Cached(lat: config.lat, lon: config.lon, reply: self)
    UserDefaults(suiteName: SharedStore.group)?
      .set(try? JSONEncoder().encode(cached), forKey: SharedStore.replyKey)
  }

  var zone: TimeZone { TimeZone(secondsFromGMT: utc_offset_seconds) ?? .current }

  func snapshot(at date: Date) -> Snapshot? {
    let now = date.timeIntervalSince1970
    guard let i = hourly.time.lastIndex(where: { $0 <= now }),
      let temp = hourly.temperature_2m[i],
      let d = daily.time.lastIndex(where: { $0 <= now }),
      let high = daily.temperature_2m_max[d], let low = daily.temperature_2m_min[d]
    else { return nil }
    // Only Open-Meteo stamps rain at the end of its hour.
    let shift = source == "weatherkit" ? 0 : 1
    let last = hourly.time.count - 1
    func code(_ n: Int) -> Int { hourly.weather_code[min(n + shift, last)] ?? 0 }
    func chance(_ n: Int) -> Double { hourly.precipitation_probability[min(n + shift, last)] ?? 0 }
    let next = (i + 1..<min(i + 7, hourly.time.count)).compactMap { n -> Snapshot.Hour? in
      guard let temp = hourly.temperature_2m[n] else { return nil }
      let time = hourly.time[n]
      return .init(
        date: Date(timeIntervalSince1970: time), temp: temp,
        code: code(n), rainChance: chance(n), sun: sunHeight(at: time))
    }
    // The live reading while it is fresh, as in the app.
    let live = current.flatMap { abs(now - $0.time) < 50 * 60 ? $0 : nil }
    return Snapshot(
      temp: live?.temperature_2m ?? temp, code: live?.weather_code ?? code(i),
      high: high, low: low,
      sun: sunHeight(at: now), hours: next, legal: legal)
  }

  /// 1 at noon, 0 at the horizon, -1 in the middle of the night.
  private func sunHeight(at t: Double) -> Double {
    guard let d = daily.time.lastIndex(where: { $0 <= t }),
      let rise = daily.sunrise[d], let set = daily.sunset[d], set > rise
    else { return 0.4 }
    if t >= rise && t <= set { return sin((t - rise) / (set - rise) * .pi) }
    let night = 86_400 - (set - rise)
    guard night > 0 else { return 0.4 }
    let since = t > set ? t - set : t - set + 86_400
    return -sin(min(1, max(0, since / night)) * .pi)
  }
}

struct Snapshot {
  struct Hour: Identifiable {
    let date: Date
    let temp: Double
    let code: Int
    let rainChance: Double
    let sun: Double
    var id: Date { date }
  }

  let temp: Double
  let code: Int
  let high: Double
  let low: Double
  let sun: Double
  let hours: [Hour]
  var legal: URL? = nil

  static let sample = Snapshot(
    temp: 18, code: 2, high: 21, low: 12, sun: 0.8,
    hours: (1...6).map {
      .init(
        date: Date().addingTimeInterval(Double($0) * 3600), temp: 18 + Double($0 % 3), code: $0 % 4,
        rainChance: 0, sun: 0.6)
    })

  /// The first wet hour ahead, if it is dry now. The app's rule for "around
  /// 18:00", without the amounts.
  var nextWet: Hour? {
    Sky.isWet(code) ? nil : hours.first { Sky.isWet($0.code) && $0.rainChance >= 50 }
  }

  /// Which picture of the presenter, as `Mood.of` in the app picks it.
  func mood(at date: Date, in zone: TimeZone) -> String {
    switch code {
    case 95...99: return "alarmed"
    case 71...77, 85, 86: return "snow"
    case 51...: return "rain"
    default: break
    }
    if temp >= 30 { return "hot" }
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = zone
    let hour = calendar.component(.hour, from: date)
    if sun < 0, hour >= 22 || hour < 6 { return "sleepy" }
    return code < 2 ? "happy" : "calm"
  }

  /// Which of the presenter's lines in `Localizable.xcstrings`.
  var topic: String {
    switch code {
    case 95...99: return "thunder"
    case 71...77, 85, 86: return "snow"
    case 51...: return "rain"
    default: break
    }
    if let next = nextWet { return Sky.isSnow(next.code) ? "snowSoon" : "rainSoon" }
    switch code {
    case 45, 48: return "fog"
    case 2...: return "clouds"
    default: return sun < 0 ? "clearNight" : "clear"
    }
  }
}

enum Sky {
  static func symbol(_ code: Int, sun: Double) -> String {
    let night = sun < 0
    switch code {
    case 0, 1: return night ? "moon.stars.fill" : "sun.max.fill"
    case 2: return night ? "cloud.moon.fill" : "cloud.sun.fill"
    case 45, 48: return "cloud.fog.fill"
    case 51...55: return "cloud.drizzle.fill"
    case 56, 57, 66, 67: return "cloud.sleet.fill"
    case 65, 82: return "cloud.heavyrain.fill"
    case 61...63, 80, 81: return "cloud.rain.fill"
    case 71...77, 85, 86: return "cloud.snow.fill"
    case 95...99: return "cloud.bolt.rain.fill"
    default: return "cloud.fill"
    }
  }

  static func isWet(_ code: Int) -> Bool { code >= 51 }

  static func isSnow(_ code: Int) -> Bool { (71...77).contains(code) || code == 85 || code == 86 }
}

/// The colours of `lib/widgets/look.dart`.
struct Look {
  let room: Color
  let ink: Color
  let soft: Color
  let desk: Color
  let tint: Color

  init(_ presenter: String, night: Bool) {
    let (day, dim, dark, lit): (UInt32, UInt32, UInt32, UInt32)
    switch presenter {
    case "paige": (day, dim, dark, lit) = (0xF5C4B3, 0x712B13, 0x4A1B0C, 0xFAECE7)
    case "puff": (day, dim, dark, lit) = (0xCECBF6, 0x3C3489, 0x26215C, 0xEEEDFE)
    case "none": (day, dim, dark, lit) = (0x9FE1CB, 0x085041, 0x04342C, 0xE1F5EE)
    default: (day, dim, dark, lit) = (0xB5D4F4, 0x0C447C, 0x042C53, 0xE6F1FB)
    }
    room = Color(rgb: night ? dim : day)
    ink = Color(rgb: night ? lit : dark)
    soft = Color(rgb: night ? day : dim)
    desk = Color(rgb: dark)
    tint = Color(rgb: day)
  }
}

extension Color {
  fileprivate init(rgb: UInt32) {
    self.init(
      red: Double(rgb >> 16 & 0xFF) / 255, green: Double(rgb >> 8 & 0xFF) / 255,
      blue: Double(rgb & 0xFF) / 255)
  }
}
