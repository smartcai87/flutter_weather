import Flutter
import SwiftUI
import UIKit

/// The app's only chrome, drawn by SwiftUI so that it is the system's own
/// Liquid Glass over the Flutter page. See `lib/widgets/glass_bar.dart`.
final class GlassBarFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?
  ) -> FlutterPlatformView {
    GlassBarView(frame: frame, id: viewId, args: args, messenger: messenger)
  }
}

private final class GlassBarModel: ObservableObject {
  @Published var dark = false
  @Published var citiesLabel = ""
  @Published var settingsLabel = ""

  func update(_ args: Any?) {
    guard let args = args as? [String: Any] else { return }
    dark = args["dark"] as? Bool ?? false
    citiesLabel = args["citiesLabel"] as? String ?? ""
    settingsLabel = args["settingsLabel"] as? String ?? ""
  }
}

private final class GlassBarView: NSObject, FlutterPlatformView {
  private let host: UIHostingController<GlassBar>
  private let model = GlassBarModel()
  private let channel: FlutterMethodChannel

  init(frame: CGRect, id: Int64, args: Any?, messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(
      name: "flutter_weather/glass_bar_\(id)", binaryMessenger: messenger)
    model.update(args)
    let channel = channel
    host = UIHostingController(
      rootView: GlassBar(model: model) { channel.invokeMethod($0, arguments: nil) })
    super.init()
    host.view.frame = frame
    host.view.backgroundColor = .clear
    host.safeAreaRegions = []
    host.overrideUserInterfaceStyle = model.dark ? .dark : .light
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "update", let self {
        model.update(call.arguments)
        host.overrideUserInterfaceStyle = model.dark ? .dark : .light
      }
      result(nil)
    }
  }

  func view() -> UIView { host.view }
}

private struct GlassBar: View {
  @ObservedObject var model: GlassBarModel
  let send: (String) -> Void

  var body: some View {
    HStack(spacing: 0) {
      button("list.bullet", model.citiesLabel, "cities")
      button("gearshape", model.settingsLabel, "settings")
    }
    .glass(in: Capsule())
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  private func button(_ symbol: String, _ label: String, _ action: String) -> some View {
    Button {
      send(action)
    } label: {
      Image(systemName: symbol)
        .font(.system(size: 18, weight: .medium))
        .foregroundStyle(model.dark ? .white : .black)
        .frame(width: 50, height: 46)
        .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .accessibilityLabel(label)
  }
}

extension View {
  @ViewBuilder
  fileprivate func glass(in shape: some Shape) -> some View {
    if #available(iOS 26, *) {
      glassEffect(.regular.interactive(), in: shape)
    } else {
      background(.ultraThinMaterial, in: shape)
    }
  }
}
