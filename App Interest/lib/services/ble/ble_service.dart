import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';

/// BLE service for proximity discovery using flutter_reactive_ble.
///
/// Notes:
/// - iOS does not allow custom scan intervals; Android does via manufacturer params
///   but flutter_reactive_ble abstracts this. We use ScanMode.lowPower by default
///   and briefly ramp to lowLatency when app is foreground.
/// - Advertising requires peripheral support. iOS allows only while foreground
///   (unless MFi/Background modes), Android supports background with proper perms.
class BleDiscoveryService {
  final FlutterReactiveBle _ble;

  final Uuid serviceUuid;
  final Uuid ephemeralIdCharUuid;

  StreamSubscription<DiscoveredDevice>? _scanSub;
  StreamSubscription<ConnectionStateUpdate>? _connSub;

  final StreamController<DiscoveredDevice> _devicesCtrl =
      StreamController.broadcast();

  BleDiscoveryService({
    FlutterReactiveBle? ble,
    required this.serviceUuid,
    required this.ephemeralIdCharUuid,
  }) : _ble = ble ?? FlutterReactiveBle();

  Stream<DiscoveredDevice> get discoveredDevices => _devicesCtrl.stream;

  Future<void> startScanning({bool foregroundHighAccuracy = true}) async {
    await stopScanning();
    final mode = foregroundHighAccuracy ? ScanMode.lowLatency : ScanMode.lowPower;
    _scanSub = _ble
        .scanForDevices(withServices: [serviceUuid], scanMode: mode)
        .listen(_devicesCtrl.add, onError: _devicesCtrl.addError);
  }

  Future<void> stopScanning() async {
    await _scanSub?.cancel();
    _scanSub = null;
  }

  /// Connects and reads the ephemeral ID characteristic if needed.
  Future<List<int>> readEphemeralId(String deviceId) async {
    final characteristic = QualifiedCharacteristic(
      deviceId: deviceId,
      serviceId: serviceUuid,
      characteristicId: ephemeralIdCharUuid,
    );
    final data = await _ble.readCharacteristic(characteristic);
    return data;
  }

  void dispose() {
    _devicesCtrl.close();
    _scanSub?.cancel();
    _connSub?.cancel();
  }
}

/// Recommended parameters for battery efficiency.
class BleParams {
  /// Foreground: short bursts of lowLatency scans followed by lowPower.
  static const Duration foregroundBurst = Duration(seconds: 10);
  static const Duration foregroundRest = Duration(seconds: 20);

  /// Background: mostly lowPower scanning, avoid frequent wakeups.
  static const Duration backgroundCycle = Duration(minutes: 5);
}


