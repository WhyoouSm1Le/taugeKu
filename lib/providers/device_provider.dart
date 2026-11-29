import 'dart:async';

import 'package:flutter/material.dart';
import 'package:taugeku_mobile03/models/device_model.dart';
import 'package:taugeku_mobile03/providers/user_scoped_provider.dart';
import 'package:taugeku_mobile03/service/device_service.dart';

class DeviceProvider extends UserScopedProvider {
  final DeviceService _service;

  DeviceProvider({DeviceService? service}) : _service = service ?? DeviceService();

  StreamSubscription<List<DeviceModel>>? _subscription;
  StreamSubscription<bool>? _connectionSubscription;

  List<DeviceModel> _devices = [];
  bool _isLoading = false;
  bool _hasError = false;
  bool? _isConnected;

  List<DeviceModel> get devices => List.unmodifiable(_devices);
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;

  bool? get isConnected => _isConnected;
  int get onlineCount => _devices.where((d) => d.isOnline).length;
  int get offlineCount => _devices.length - onlineCount;

  DeviceModel? get selectedDevice {
    if (_devices.isEmpty) return null;
    for (final device in _devices) {
      if (device.isOnline) return device;
    }
    return _devices.first;
  }

  @override
  void onUserChanged(String? newUserId) {
    _subscription?.cancel();
    _subscription = null;
    _connectionSubscription?.cancel();
    _connectionSubscription = null;
    _devices = [];
    _hasError = false;
    _isConnected = null;
    _isLoading = newUserId != null;
    if (newUserId == null) return;

    _connectionSubscription = _service.watchConnection().listen(
      (connected) {
        _isConnected = connected;
        notifyListeners();
      },
      onError: (Object error) => debugPrint('Gagal membaca status koneksi: $error'),
    );

    _subscription = _service.watchDevices(newUserId).listen(
      (list) {
        _devices = list;
        _isLoading = false;
        _hasError = false;
        notifyListeners();
      },
      onError: (Object error) {
        debugPrint('Gagal membaca perangkat: $error');
        _hasError = true;
        _isLoading = false;
        notifyListeners();
      }
    );
  }

  Future<String?> addDevice(DeviceModel device) async {
    final uid = userId;
    if (uid == null) return 'Anda belum login';
    try {
      await _service.addDevice(uid, device);
      return null;
    } on DeviceAlreadyExistsException {
      return 'ID ${device.id} sudah dipakai. Gunakan ID lain.';
    } catch (e) {
      debugPrint('Gagal menambahkan perangkat: $e');
      return 'Gagal menambah perangkat. Periksa koneksi internet.';
    }
  }

  Future<String?> updateDevice(DeviceModel device) async {
    final uid = userId;
    if (uid == null) return 'Anda belum login.';
    try {
      await _service.updateDevice(uid, device);
      return null;
    } catch (e) {
      debugPrint('Gagal mengubah perangkat: $e');
      return 'Gagal menyimpan perubahan. Periksa koneksi internet.';
    }
  } 

  Future<String?> deleteDevice(String deviceId) async {
    final uid = userId;
    if (uid == null) return 'Anda belum login.';
    try {
      await _service.deleteDevice(uid, deviceId);
      return null;
    } catch (e) {
      debugPrint('Gagal menghapus perangkat: $e');
      return 'Gagal menghapus perangkat. Periksa koneksi internet.';
    }
  }

  Future<bool> refresh() async {
    final uid = userId;
    if (uid == null) return false;
    try {
      await _service.refreshFromServer(uid);
      return true;
    } catch (e) {
      debugPrint('Refresh gagal: $e');
      return false;
    }
  }

  String nextDeviceId() {
    var number = _devices.length + 1;
    String candidate;
    do {
      candidate = 'WMS-${number.toString().padLeft(3, '0')}';
      number++;
    } while (_devices.any((d) => d.id == candidate));
    return candidate;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _connectionSubscription?.cancel();
    super.dispose();
  }
}