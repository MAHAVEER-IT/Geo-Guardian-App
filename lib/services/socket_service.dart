import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../config/app_config.dart';

/// Service for managing Socket.IO connections and events
class SocketService {
  IO.Socket? _socket;
  bool _isConnected = false;

  bool get isConnected => _isConnected;

  void connect() {
    try {
      _socket = IO.io(
        AppConfig.baseUrl,
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .disableAutoConnect()
            .build(),
      );

      _socket?.connect();

      _socket?.onConnect((_) {
        _isConnected = true;
        debugPrint('[INFO] Socket.IO connected');
      });

      _socket?.onDisconnect((_) {
        _isConnected = false;
        debugPrint('[WARNING] Socket.IO disconnected');
      });

      _socket?.onError((error) {
        debugPrint('[ERROR] Socket.IO error: $error');
      });
    } catch (e) {
      debugPrint('[ERROR] Socket initialization failed: $e');
    }
  }

  void sendDangerAlert({
    required double latitude,
    required double longitude,
    String? message,
  }) {
    try {
      if (!_isConnected) {
        debugPrint('[WARNING] Socket not connected, cannot send alert');
        return;
      }

      final payload = {
        'lat': latitude,
        'lng': longitude,
        'msg': message ?? 'User entered danger zone!',
        'timestamp': DateTime.now().toIso8601String(),
      };

      _socket?.emit(AppConfig.dangerAlertEvent, payload);
      debugPrint('[INFO] Socket event emitted: ${AppConfig.dangerAlertEvent}');
      debugPrint('[DATA] $payload');
    } catch (e) {
      debugPrint('[ERROR] Socket emit failed: $e');
    }
  }

  void on(String event, Function(dynamic) callback) {
    _socket?.on(event, callback);
  }

  void disconnect() {
    _socket?.disconnect();
    _isConnected = false;
    debugPrint('[INFO] Socket disconnected');
  }

  void dispose() {
    disconnect();
    _socket?.dispose();
  }
}
