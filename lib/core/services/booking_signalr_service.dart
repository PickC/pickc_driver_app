import 'dart:async';
import 'package:signalr_netcore/signalr_client.dart';
import 'storage_service.dart';

/// Manages the SignalR connection to the PickC BookingHub.
/// Used after a driver accepts a booking — listens for customer cancellations.
class BookingSignalRService {
  static const _hubUrl =
      'https://pickcapi-atgcb7d4afccanav.centralindia-01.azurewebsites.net/hubs/booking';

  final StorageService _storageService;

  BookingSignalRService({required StorageService storageService})
      : _storageService = storageService;

  HubConnection? _hub;
  bool _isConnected = false;
  String? _watchedBookingNo;

  final _cancelController = StreamController<String>.broadcast();

  /// Emits the bookingNo whenever the customer cancels the booking.
  Stream<String> get onBookingCancelled => _cancelController.stream;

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

    _hub!.onclose(({error}) => _isConnected = false);

    _hub!.onreconnected(({connectionId}) async {
      _isConnected = true;
      // Re-watch booking after automatic reconnect
      if (_watchedBookingNo != null) {
        await _invokeWatch(_watchedBookingNo!);
      }
    });

    _hub!.onreconnecting(({error}) => _isConnected = false);

    // Customer cancelled the booking
    _hub!.on('BookingCancelled', (args) {
      if (args == null || args.isEmpty) return;
      final raw = args[0];
      String? bookingNo;
      if (raw is Map<String, dynamic>) {
        bookingNo = raw['bookingNo'] as String?;
      } else if (raw is String) {
        bookingNo = raw;
      }
      if (bookingNo != null && bookingNo.isNotEmpty) {
        _cancelController.add(bookingNo);
      }
    });

    try {
      await _hub!.start();
      _isConnected = true;
    } catch (e) {
      _isConnected = false;
      rethrow;
    }
  }

  // ── Hub methods ───────────────────────────────────────────────────────────

  /// Called immediately after driver accepts a booking.
  Future<void> watchBooking(String bookingNo) async {
    _watchedBookingNo = bookingNo;
    await _invokeWatch(bookingNo);
  }

  Future<void> _invokeWatch(String bookingNo) async {
    if (!_isConnected || _hub == null) return;
    try {
      await _hub!.invoke('WatchBookingAsDriver', args: [bookingNo]);
    } catch (_) {}
  }

  /// Called when the booking is completed or cancelled.
  Future<void> stopWatching() async {
    final bookingNo = _watchedBookingNo;
    _watchedBookingNo = null;
    if (!_isConnected || _hub == null || bookingNo == null) return;
    try {
      await _hub!.invoke('StopWatchingBooking', args: [bookingNo]);
    } catch (_) {}
  }

  Future<void> disconnect() async {
    await stopWatching();
    try {
      await _hub?.stop();
    } catch (_) {}
    _isConnected = false;
    _hub = null;
  }

  void dispose() {
    _cancelController.close();
    disconnect();
  }
}
