import 'package:taugeku_mobile03/core/rtdb_utils.dart';
import 'package:taugeku_mobile03/models/device_model.dart';
import 'package:taugeku_mobile03/service/rtdb_paths.dart';

class DeviceAlreadyExistsException implements Exception {
  final String deviceId;
  DeviceAlreadyExistsException(this.deviceId);

  @override
  String toString() => 'Perangkat dengan ID $deviceId sudah ada.';
}

//CRUD
class DeviceService {
  Stream<List<DeviceModel>> watchDevices(String uid) {
    return RtdbPaths.devices(uid).onValue.map((event) {
      final all = asStringMap(event.snapshot.value);
      final list = [
        for (final entry in all.entries)
          DeviceModel.fromRtdb(entry.key, asStringMap(entry.value)),
      ];
      list.sort((a, b) => a.id.compareTo(b.id));
      return list;
    });
  }

  Stream<bool> watchConnection() {
    return RtdbPaths.connectionState().onValue.map((event) => event.snapshot.value == true);
  }

  Future<void> addDevice(String uid, DeviceModel device) async {
    final ref = RtdbPaths.device(uid, device.id);
    final existing = await ref.get();
    if (existing.exists) throw DeviceAlreadyExistsException(device.id);

    await ref.set(device.toNewDeviceMap());
  }

  Future<void> updateDevice(String uid, DeviceModel device) {
    return RtdbPaths.device(uid, device.id).update(device.toUpdateMap());
  }

  Future<void> deleteDevice(String uid, String deviceId) {
    return RtdbPaths.device(uid, deviceId).remove();
  }

  Future<void> refreshFromServer(String uid) async {
    await RtdbPaths.devices(uid).get().timeout(const Duration(seconds: 10));
  }
}