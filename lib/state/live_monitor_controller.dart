import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/live_sock_data.dart';
import '../repositories/sock_repository.dart';

/// حالة مراقبة البيانات الحية.
enum LiveMonitorStatus {
  initial,
  loading,
  connected,
  noData,
  error,
  permissionDenied,
}

/// يدير اشتراكًا واحدًا مع SockRepository ويوفر الحالة للشاشات.
class LiveMonitorController extends ChangeNotifier {
  final SockRepository _repository;

  LiveMonitorStatus _status = LiveMonitorStatus.initial;
  LiveSockData? _lastData;
  SockErrorEvent? _lastError;
  DateTime? _lastUpdateAt;
  StreamSubscription<SockStreamEvent>? _subscription;
  bool _disposed = false;

  LiveMonitorController({required SockRepository repository})
      // ignore: prefer_initializing_formals
      : _repository = repository;

  LiveMonitorStatus get status => _status;
  LiveSockData? get lastData => _lastData;
  SockErrorEvent? get lastError => _lastError;
  DateTime? get lastUpdateAt => _lastUpdateAt;
  bool get isStarted => _subscription != null;

  void start() {
    if (_disposed) return;
    if (_subscription != null) return;

    _status = LiveMonitorStatus.loading;
    _lastError = null;
    _safeNotify();

    _subscription = _repository.watch().listen(
      _onEvent,
      onError: _onStreamError,
      cancelOnError: false,
    );
  }

  void stop() {
    _subscription?.cancel();
    _subscription = null;

    _status = LiveMonitorStatus.initial;
    _lastData = null;
    _lastError = null;
    _lastUpdateAt = null;

    if (!_disposed) {
      _safeNotify();
    }
  }

  void _onEvent(SockStreamEvent event) {
    if (_disposed) return;

    switch (event) {
      case SockDataEvent(:final data):
        _lastError = null;
        _lastUpdateAt = DateTime.now();

        if (_isEmptyData(data)) {
          _status = LiveMonitorStatus.noData;
          _lastData = null;
        } else {
          _status = LiveMonitorStatus.connected;
          _lastData = data;
        }
        _safeNotify();

      case SockErrorEvent():
        _lastError = event;
        _status = event.type == SockErrorType.permissionDenied
            ? LiveMonitorStatus.permissionDenied
            : LiveMonitorStatus.error;
        _safeNotify();
    }
  }

  void _onStreamError(Object error, StackTrace stackTrace) {
    if (_disposed) return;

    _lastError = SockRepository.mapError(error) as SockErrorEvent;
    _status = _lastError!.type == SockErrorType.permissionDenied
        ? LiveMonitorStatus.permissionDenied
        : LiveMonitorStatus.error;
    _safeNotify();
  }

  bool _isEmptyData(LiveSockData data) {
    return data.sensors.isEmpty &&
        !data.systemEnabled &&
        data.uptimeMs == null;
  }

  void _safeNotify() {
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _subscription?.cancel();
    _subscription = null;
    super.dispose();
  }
}