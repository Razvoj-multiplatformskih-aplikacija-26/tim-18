import CoreLocation
import Flutter
import UIKit

/// The native side of `LocationApi` (pigeons/location_api.dart): one fresh
/// position from CoreLocation, with the permission asked the first time.
///
/// Every answer is a `LocationAnswer`; nothing here throws to Dart, so the app
/// always gets a reason it can put into words (no permission, location off,
/// no position in time).
public class MarshalLocationPlugin: NSObject, FlutterPlugin, LocationApi, CLLocationManagerDelegate {
  /// How long to wait for a position before saying there is none.
  private static let timeout: TimeInterval = 15

  private let manager = CLLocationManager()
  private var waiting: [(Result<LocationAnswer, Error>) -> Void] = []
  private var timer: DispatchWorkItem?
  private var locating = false

  public static func register(with registrar: FlutterPluginRegistrar) {
    let instance = MarshalLocationPlugin()
    LocationApiSetup.setUp(binaryMessenger: registrar.messenger(), api: instance)
  }

  override init() {
    super.init()
    manager.delegate = self
    manager.desiredAccuracy = kCLLocationAccuracyBest
  }

  func currentPosition(completion: @escaping (Result<LocationAnswer, Error>) -> Void) {
    // Asking whether location is on can block, so it is not asked on the main thread.
    DispatchQueue.global(qos: .userInitiated).async {
      let enabled = CLLocationManager.locationServicesEnabled()
      DispatchQueue.main.async {
        guard enabled else {
          completion(.success(LocationAnswer(status: .servicesOff, reading: nil)))
          return
        }
        self.waiting.append(completion)
        // A request is already running: this one gets the same answer.
        if self.waiting.count > 1 { return }
        self.continueWith(self.status)
      }
    }
  }

  private var status: CLAuthorizationStatus {
    if #available(iOS 14.0, *) { return manager.authorizationStatus }
    return CLLocationManager.authorizationStatus()
  }

  private func continueWith(_ status: CLAuthorizationStatus) {
    switch status {
    case .notDetermined:
      // The system asks the user; the answer comes to locationManagerDidChangeAuthorization.
      manager.requestWhenInUseAuthorization()
    case .denied, .restricted:
      finish(LocationAnswer(status: .permissionDenied, reading: nil))
    default:
      locate()
    }
  }

  private func locate() {
    guard !locating else { return }
    locating = true
    let timer = DispatchWorkItem { [weak self] in
      self?.finish(LocationAnswer(status: .failed, reading: nil))
    }
    self.timer = timer
    DispatchQueue.main.asyncAfter(deadline: .now() + Self.timeout, execute: timer)
    manager.requestLocation()
  }

  private func finish(_ answer: LocationAnswer) {
    timer?.cancel()
    timer = nil
    locating = false
    let callbacks = waiting
    waiting = []
    callbacks.forEach { $0(.success(answer)) }
  }

  // MARK: CLLocationManagerDelegate

  public func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    authorizationChanged()
  }

  public func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
    authorizationChanged()
  }

  private func authorizationChanged() {
    // Also called once when the manager is made; only a waiting request cares.
    guard !waiting.isEmpty, status != .notDetermined else { return }
    continueWith(status)
  }

  public func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    // A negative accuracy means the fix is not valid; the timer ends the wait.
    guard !waiting.isEmpty, let location = locations.last, location.horizontalAccuracy >= 0 else { return }
    let reading = LocationReading(
      latitude: location.coordinate.latitude,
      longitude: location.coordinate.longitude,
      accuracyMeters: location.horizontalAccuracy
    )
    finish(LocationAnswer(status: .ok, reading: reading))
  }

  public func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    guard !waiting.isEmpty else { return }
    if let failure = error as? CLError, failure.code == .denied {
      finish(LocationAnswer(status: .permissionDenied, reading: nil))
    } else {
      finish(LocationAnswer(status: .failed, reading: nil))
    }
  }
}
