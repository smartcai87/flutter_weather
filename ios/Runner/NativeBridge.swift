import CoreLocation
import Flutter
import MapKit
import UIKit
import WidgetKit

/// The iOS side of `lib/services/native.dart`: location, place names, links
/// and the widgets' shared settings.
final class NativeBridge: NSObject, CLLocationManagerDelegate {
  private let channel: FlutterMethodChannel
  private let manager = CLLocationManager()
  private let geocoder = CLGeocoder()
  private var waiting: [(language: String, result: FlutterResult)] = []

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "flutter_weather/native", binaryMessenger: messenger)
    super.init()
    manager.delegate = self
    // A forecast covers kilometres; asking for more would only cost battery.
    manager.desiredAccuracy = kCLLocationAccuracyKilometer
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result)
    }
  }

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "weatherKit":
      guard let lat = args["lat"] as? Double, let lon = args["lon"] as? Double else {
        result(FlutterError(code: "coordinates", message: nil, details: nil))
        return
      }
      Task { @MainActor in
        do {
          let data = try await AppleForecast.fetch(lat: lat, lon: lon)
          if let shared = UserDefaults(suiteName: SharedStore.group),
            let config = shared.dictionary(forKey: SharedStore.configKey),
            config["lat"] as? Double == lat, config["lon"] as? Double == lon
          {
            shared.set(data, forKey: SharedStore.appForecastKey)
            WidgetCenter.shared.reloadTimelines(ofKind: "WeatherWidget")
          }
          result(String(decoding: data, as: UTF8.self))
        } catch {
          result(FlutterError(code: "weatherKit", message: error.localizedDescription, details: nil))
        }
      }
    case "searchCities", "cityName":
      let locale = Locale(identifier: args["language"] as? String == "zh" ? "zh-Hans" : "en")
      Task { @MainActor in
        do {
          if let query = args["query"] as? String {
            let request = MKLocalSearch.Request()
            request.naturalLanguageQuery = query
            request.resultTypes = .address
            if #available(iOS 18.0, *) {
              request.addressFilter = MKAddressFilter(
                including: [.locality, .subAdministrativeArea, .administrativeArea])
            }
            let matches = try await MKLocalSearch(request: request).start()
            result(matches.mapItems.compactMap { Self.city($0.placemark) })
          } else if let lat = args["lat"] as? Double, let lon = args["lon"] as? Double {
            let marks = try await CLGeocoder().reverseGeocodeLocation(
              CLLocation(latitude: lat, longitude: lon), preferredLocale: locale)
            result(marks.compactMap(Self.city).first)
          } else {
            result(FlutterError(code: "arguments", message: nil, details: nil))
          }
        } catch let error as MKError where error.code == .placemarkNotFound {
          result([])
        } catch let error as CLError where error.code == .geocodeFoundNoResult {
          result(nil)
        } catch {
          result(FlutterError(code: "city", message: error.localizedDescription, details: nil))
        }
      }
    case "locate":
      locate(language: args["language"] as? String ?? "en", result)
    case "convertHan":
      result(convertHan(args))
    case "syncWidget":
      syncWidget(args)
      result(nil)
    case "openUrl":
      open(call.arguments as? String)
      result(nil)
    case "openSettings":
      open(UIApplication.openSettingsURLString)
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func open(_ address: String?) {
    guard let address, let url = URL(string: address) else { return }
    UIApplication.shared.open(url)
  }

  // MARK: Location

  private static func city(_ mark: CLPlacemark) -> [String: Any]? {
    guard let point = mark.location?.coordinate,
      let name = mark.locality ?? mark.subAdministrativeArea ?? mark.administrativeArea ?? mark.name,
      !name.isEmpty else { return nil }
    return ["name": name, "region": mark.administrativeArea ?? "",
            "country": mark.country ?? "", "lat": point.latitude, "lon": point.longitude]
  }

  private func locate(language: String, _ result: @escaping FlutterResult) {
    waiting.append((language, result))
    proceed()
  }

  private func proceed() {
    guard !waiting.isEmpty else { return }
    switch manager.authorizationStatus {
    case .notDetermined: manager.requestWhenInUseAuthorization()
    case .authorizedWhenInUse, .authorizedAlways: manager.requestLocation()
    default: fail("denied")
    }
  }

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    if manager.authorizationStatus != .notDetermined { proceed() }
  }

  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    fail((error as? CLError)?.code == .denied ? "denied" : "unavailable")
  }

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    guard let location = locations.last, let language = waiting.first?.language else { return }
    let callers = waiting
    waiting = []
    geocoder.reverseGeocodeLocation(location, preferredLocale: Locale(identifier: language)) {
      placemarks, _ in
      // The name can be missing: inside China, Apple's lookup only covers China.
      // The forecast still works, and Dart calls the place "My location".
      let mark = placemarks?.first
      let place: [String: Any] = [
        "name": mark?.locality ?? mark?.administrativeArea ?? mark?.name ?? "",
        "country": mark?.country ?? "",
        "lat": location.coordinate.latitude,
        "lon": location.coordinate.longitude,
      ]
      callers.forEach { $0.result(place) }
    }
  }

  private func fail(_ code: String) {
    let callers = waiting
    waiting = []
    callers.forEach { $0.result(FlutterError(code: code, message: nil, details: nil)) }
  }

  // MARK: Chinese

  private func convertHan(_ args: [String: Any]) -> [String] {
    let texts = args["texts"] as? [String] ?? []
    let direction = args["simplified"] as? Bool == true ? "Hant-Hans" : "Hans-Hant"
    return texts.map { $0.applyingTransform(StringTransform(direction), reverse: false) ?? $0 }
  }

  // MARK: Widgets

  private func syncWidget(_ args: [String: Any]) {
    guard let shared = UserDefaults(suiteName: SharedStore.group) else { return }
    let old = shared.dictionary(forKey: SharedStore.configKey)
    if let old, NSDictionary(dictionary: old).isEqual(to: args) { return }
    if old?["lat"] as? Double != args["lat"] as? Double ||
      old?["lon"] as? Double != args["lon"] as? Double {
      shared.removeObject(forKey: SharedStore.appForecastKey)
    }
    shared.set(args, forKey: SharedStore.configKey)
    WidgetCenter.shared.reloadAllTimelines()
  }
}
