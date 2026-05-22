import 'dart:math';
import 'package:signalr_netcore/signalr_client.dart';
import 'storage_service.dart';

/// Manages the SignalR connection to the PickC TripHub.
/// Used by the driver app to push live GPS location to watching customers.
class SignalRService {
  static const _hubUrl =
      'https://pickcapi-atgcb7d4afccanav.centralindia-01.azurewebsites.net/hubs/trip';

  final StorageService _storageService;

  SignalRService({required StorageService storageService})
      : _storageService = storageService;

  HubConnection? _hub;
  bool _isConnected = false;

  bool get isConnected => _isConnected;

  // ── Connection ────────────────────────────────────────────────────────────

  Future<void> connect() async {
    if (_isConnected) return;

    _hub = HubConnectionBuilder()
        .withUrl(
          _hubUrl,
          options: HttpConnectionOptions(
            accessTokenFactory: () async =>
                await _storageService.getAccessToken() ?? '',
            requestTimeout: 30000,
          ),
        )
        .withAutomaticReconnect(retryDelays: [0, 2000, 5000, 10000, 30000])
        .build();

    _hub!.onclose(({error}) {
      _isConnected = false;
    });

    _hub!.onreconnected(({connectionId}) {
      _isConnected = true;
    });

    _hub!.onreconnecting(({error}) {
      _isConnected = false;
    });

    try {
      await _hub!.start();
      _isConnected = true;
    } catch (e) {
      _isConnected = false;
      rethrow;
    }
  }

  Future<void> disconnect() async {
    try {
      await _hub?.stop();
    } catch (_) {}
    _isConnected = false;
    _hub = null;
  }

  // ── Driver → Hub ─────────────────────────────────────────────────────────

  /// Send current GPS position to all customers watching this trip.
  /// Called every ~3 seconds during active trip.
  Future<void> sendLocation({
    required String tripId,
    required double latitude,
    required double longitude,
    double? bearing,
    double? speedKmh,
  }) async {
    if (!_isConnected || _hub == null) return;
    try {
      await _hub!.invoke('UpdateDriverLocation', args: [
        tripId,
        latitude,
        longitude,
        bearing ?? 0.0,
        speedKmh ?? 0.0,
      ]);
    } catch (_) {
      // Non-fatal — next GPS update will retry automatically
    }
  }

  /// Broadcast trip ended to all watching customers.
  Future<void> notifyTripEnded(String tripId) async {
    if (!_isConnected || _hub == null) return;
    try {
      await _hub!.invoke('NotifyTripEnded', args: [tripId]);
    } catch (_) {}
  }
}

// ── Bearing utility ───────────────────────────────────────────────────────

/// Calculate compass bearing (0-360°) from [from] to [to].
/// 0° = North, 90° = East, 180° = South, 270° = West.
double calculateBearing(
    {required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng}) {
  final lat1 = fromLat * pi / 180;
  final lat2 = toLat * pi / 180;
  final dLng = (toLng - fromLng) * pi / 180;

  final y = sin(dLng) * cos(lat2);
  final x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLng);

  return ((atan2(y, x) * 180 / pi) + 360) % 360;
}
