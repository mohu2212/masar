import Flutter
import GoogleMaps
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  /// The app is Arabic only, and Google Maps picks its label language from the
  /// preferred languages of the process. Fixing them here, before the SDK
  /// starts, keeps street names Arabic on every device.
  override init() {
    UserDefaults.standard.set(["ar"], forKey: "AppleLanguages")
    super.init()
  }

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GMSServices.provideAPIKey(mapsApiKey)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }

  /// Comes from ios/Flutter/Secrets.xcconfig through Info.plist. The SDK stops
  /// the app when it gets no key at all, so a placeholder keeps the app running
  /// with a blank map instead.
  private var mapsApiKey: String {
    let key = Bundle.main.object(forInfoDictionaryKey: "MapsApiKey") as? String ?? ""
    return key.isEmpty ? "MISSING_MAPS_API_KEY" : key
  }
}
