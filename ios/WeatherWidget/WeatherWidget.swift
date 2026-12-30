import SwiftUI
import WidgetKit

@main
struct WeatherWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "WeatherWidget", provider: Provider()) { entry in
      WeatherWidgetView(entry: entry)
        .environment(\.locale, (entry.config?.language ?? WidgetConfig.savedLanguage).locale)
        .containerBackground(for: .widget) { entry.look.room }
    }
    .configurationDisplayName("Weather")
    .description("The first city in your list.")
    .supportedFamilies([
      .systemSmall, .systemMedium, .accessoryInline, .accessoryCircular, .accessoryRectangular,
    ])
    // The desk reaches the edges.
    .contentMarginsDisabled()
  }
}

struct Entry: TimelineEntry {
  let date: Date
  let config: WidgetConfig?
  let snapshot: Snapshot?
  let zone: TimeZone

  var look: Look { Look(config?.presenter ?? "nori", night: (snapshot?.sun ?? 1) < 0) }
}

/// Fetches for itself, so the widget stays current when the app is closed.
struct Provider: TimelineProvider {
  func placeholder(in context: Context) -> Entry {
    let language = WidgetConfig.savedLanguage
    let sample = WidgetConfig(
      name: language.text("Lisbon"), lat: 38.72, lon: -9.14, fahrenheit: false,
      clock: "system", language: language)
    return Entry(date: .now, config: sample, snapshot: .sample, zone: .current)
  }

  func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
    if let config = WidgetConfig.load(), let reply = Reply.cached(for: config),
      let snapshot = reply.snapshot(at: .now)
    {
      completion(Entry(date: .now, config: config, snapshot: snapshot, zone: reply.zone))
    } else {
      completion(placeholder(in: context))
    }
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
    guard let config = WidgetConfig.load() else {
      // The app reloads the timeline once a city is chosen.
      let empty = Entry(date: .now, config: nil, snapshot: nil, zone: .current)
      completion(Timeline(entries: [empty], policy: .never))
      return
    }
    Task {
      let fresh = try? await Reply.fetch(config)
      fresh?.save(for: config)
      let reply = fresh ?? Reply.cached(for: config)

      // One entry now, then one at the top of each of the next six hours.
      let now = Date.now
      let thisHour = Calendar.current.dateInterval(of: .hour, for: now)?.start ?? now
      let dates = [now] + (1...6).map { thisHour.addingTimeInterval(Double($0) * 3600) }
      let entries = dates.map { date in
        Entry(
          date: date, config: config, snapshot: reply?.snapshot(at: date),
          zone: reply?.zone ?? .current)
      }
      let wait: TimeInterval = fresh == nil ? 15 * 60 : 60 * 60
      completion(Timeline(entries: entries, policy: .after(now.addingTimeInterval(wait))))
    }
  }
}

struct WeatherWidgetView: View {
  @Environment(\.widgetFamily) private var family
  @Environment(\.showsWidgetContainerBackground) private var hasBackground
  @Environment(\.widgetRenderingMode) private var rendering
  let entry: Entry

  /// Tinted, clear and StandBy widgets lose their background, and with it the
  /// room and the desk. White reads on all of them.
  private var isPlain: Bool { !hasBackground || rendering != .fullColor }
  private var ink: Color { isPlain ? .white : entry.look.ink }
  private var soft: Color { isPlain ? .white.opacity(0.85) : entry.look.soft }

  var body: some View {
    if let config = entry.config, let now = entry.snapshot {
      switch family {
      case .accessoryInline:
        Label(
          "\(config.temp(now.temp)) \(config.name)",
          systemImage: Sky.symbol(now.code, sun: now.sun))
      case .accessoryCircular:
        Gauge(value: now.temp, in: now.low...max(now.high, now.low + 1)) {
          Image(systemName: Sky.symbol(now.code, sun: now.sun))
        } currentValueLabel: {
          Text(config.temp(now.temp))
        }
        .gaugeStyle(.accessoryCircular)
      case .accessoryRectangular:
        VStack(alignment: .leading, spacing: 1) {
          Label(config.name, systemImage: Sky.symbol(now.code, sun: now.sun))
            .font(.headline)
            .widgetAccentable()
          Text(config.temp(now.temp)).font(.title2.weight(.medium))
          range(config, now).font(.caption)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
      case .systemMedium:
        medium(config, now).overlay(alignment: .topTrailing) { credit(now) }
      default:
        small(config, now).overlay(alignment: .topTrailing) { credit(now) }
      }
    } else if family == .accessoryInline || family == .accessoryCircular {
      Image(systemName: "cloud.sun.fill")
    } else {
      let message: LocalizedStringKey =
        entry.config == nil ? "Open the app to choose a city." : "No connection yet."
      Text(message)
        .font(.callout)
        .foregroundStyle(family == .accessoryRectangular ? .white : ink)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        .padding(family == .accessoryRectangular ? 0 : 16)
    }
  }

  @ViewBuilder private func credit(_ now: Snapshot) -> some View {
    if let url = now.legal {
      Link(destination: url) {
        Text(verbatim: " Weather")
          .font(.system(size: 10, weight: .medium))
          .foregroundStyle(ink)
      }
      .padding(.trailing, 10)
      .padding(.top, 8)
    }
  }

  /// The presenter behind the desk, and on the desk what they say.
  private func small(_ config: WidgetConfig, _ now: Snapshot) -> some View {
    VStack(spacing: 0) {
      ZStack(alignment: .topLeading) {
        presenter(config, now, width: 88)
          .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
        VStack(alignment: .leading, spacing: 0) {
          Text(config.name)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(soft)
          Text(config.temp(now.temp))
            .font(.system(size: 40, weight: .semibold))
            .foregroundStyle(ink)
            .widgetAccentable()
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .padding(.top, 14)
        .padding(.leading, 16)
        .padding(.trailing, config.presenter == "none" && now.legal == nil ? 16 : 74)
      }
      Text(config.line(for: now, in: entry.zone))
        .font(.footnote.weight(.medium))
        .foregroundStyle(.white)
        .lineLimit(2)
        .minimumScaleFactor(0.8)
        .frame(maxWidth: .infinity, minHeight: 46, maxHeight: 46, alignment: .leading)
        .padding(.horizontal, 16)
        .background(desk)
    }
  }

  /// The same desk, with the next hours along its front.
  private func medium(_ config: WidgetConfig, _ now: Snapshot) -> some View {
    VStack(spacing: 0) {
      HStack(alignment: .bottom, spacing: 4) {
        VStack(alignment: .leading, spacing: 4) {
          HStack(spacing: 8) {
            Text(config.name).font(.subheadline.weight(.semibold)).foregroundStyle(soft)
            range(config, now).font(.footnote).foregroundStyle(soft).layoutPriority(1)
          }
          .lineLimit(1)
          HStack(alignment: .center, spacing: 12) {
            Text(config.temp(now.temp))
              .font(.system(size: 40, weight: .semibold))
              .lineLimit(1)
              .fixedSize()
              .widgetAccentable()
            Text(config.line(for: now, in: entry.zone))
              .font(.callout.weight(.semibold))
              .lineLimit(2)
              .minimumScaleFactor(0.75)
          }
          .foregroundStyle(ink)
          Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.top, 14)
        presenter(config, now, width: 108)
      }
      .padding(.leading, 16)
      .padding(.trailing, 10)
      hours(config, now)
        .padding(.horizontal, 10)
        .frame(height: 50)
        .background(desk)
    }
  }

  private var desk: Color { isPlain ? .clear : entry.look.desk }

  @ViewBuilder private func presenter(
    _ config: WidgetConfig, _ now: Snapshot, width: CGFloat
  ) -> some View {
    if config.presenter != "none" {
      // Stands on the desk, or behind it where there is less room than that.
      Color.clear
        .frame(width: width)
        .frame(maxHeight: width * 280 / 240)
        .overlay(alignment: .top) {
          portrait("\(config.presenter)-\(now.mood(at: entry.date, in: entry.zone))")
            .aspectRatio(contentMode: .fit)
            .frame(width: width)
        }
        .clipped()
        .accessibilityHidden(true)
    }
  }

  @ViewBuilder private func portrait(_ name: String) -> some View {
    if #available(iOS 18.0, *) {
      Image(name).resizable().widgetAccentedRenderingMode(.fullColor)
    } else {
      Image(name).resizable()
    }
  }

  private func range(_ config: WidgetConfig, _ now: Snapshot) -> some View {
    HStack(spacing: 8) {
      Label(config.temp(now.high), systemImage: "arrow.up")
        .accessibilityLabel(Text("High \(config.temp(now.high))"))
      Label(config.temp(now.low), systemImage: "arrow.down")
        .accessibilityLabel(Text("Low \(config.temp(now.low))"))
    }
    .labelStyle(TightLabel())
  }

  private func hours(_ config: WidgetConfig, _ now: Snapshot) -> some View {
    HStack(spacing: 0) {
      ForEach(now.hours.prefix(5)) { hour in
        VStack(spacing: 2) {
          Text(config.hour(hour.date, in: entry.zone))
            .font(.caption2)
            .foregroundStyle(isPlain ? .white.opacity(0.85) : entry.look.tint)
          HStack(spacing: 4) {
            Image(systemName: Sky.symbol(hour.code, sun: hour.sun))
              .font(.caption2)
              .foregroundStyle(isPlain ? .white : entry.look.tint)
            Text(config.temp(hour.temp)).font(.footnote.weight(.semibold))
          }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity)
      }
    }
    .foregroundStyle(.white)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}

private struct TightLabel: LabelStyle {
  func makeBody(configuration: Configuration) -> some View {
    HStack(spacing: 2) {
      configuration.icon.imageScale(.small)
      configuration.title
    }
  }
}

#Preview(as: .systemMedium) {
  WeatherWidget()
} timeline: {
  Entry(
    date: .now,
    config: WidgetConfig(name: "Lisbon", lat: 38.72, lon: -9.14, fahrenheit: false, clock: "h24"),
    snapshot: .sample, zone: .current)
}
