import Foundation

/// What the app writes and the widgets read, through their App Group.
enum SharedStore {
  static let group = "group.com.cxjwin.FlutterWeather"
  static let configKey = "widget.config"
  static let appForecastKey = "widget.appForecast"
  static let replyKey = "widget.reply"
}
