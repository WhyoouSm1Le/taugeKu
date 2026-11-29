import 'package:taugeku_mobile03/core/app_constants.dart';
import 'package:taugeku_mobile03/core/rtdb_utils.dart';

class DeviceModel {
  final String id;
  final String name;
  final String location;
  final int wateringSeconds;
  final String autoWateringTimes;
  final bool isOnline;
  final double? temperature;
  final double? humidity;
  final double? light;
  final DateTime? lastSeen;
  final DateTime? lastWatering;

  DeviceModel({
    required this.id,
    required this.name,
    required this.location,
    required this.isOnline,
    this.temperature,
    this.humidity,
    this.light,
    this.lastSeen,
    this.lastWatering,
    this.wateringSeconds = AppConstants.wateringSeconds,
    this.autoWateringTimes = AppConstants.defaultAutoWateringTimes,
  });

  String get temperatureText =>
    (isOnline && temperature != null) ? '${temperature!.toStringAsFixed(1)}°C' : '--';

  String get humidityText =>
    (isOnline && humidity != null) ? '${humidity!.round()}%' : '--';

  factory DeviceModel.fromRtdb(String id, Map<String, dynamic> data) {
    final config = asStringMap(data['config']);
    final sensor = asStringMap(data['sensor']);
    final watering = asStringMap(data['lastWatering']);

    return DeviceModel(
      id: id, 
      name: asString(config['name'], fallback: 'Tanpa nama'), 
      location: asString(config['location'], fallback: '-'),
      wateringSeconds: asInt(config['wateringSeconds']) ?? AppConstants.wateringSeconds,
      autoWateringTimes: asString(
        config['autoWateringTimes'],
        fallback: AppConstants.defaultAutoWateringTimes,
      ),
      isOnline: sensor['isOnline'] == true,
      temperature: asDouble(sensor['temperature']),
      humidity: asDouble(sensor['humidity']),
      light: asDouble(sensor['light']),
      lastSeen: asDateTime(sensor['updatedAt']),
      lastWatering: asDateTime(watering['at']),
    );
  }

  Map<String, Object?> toNewDeviceMap() {
    return {
      'config': {
        'name': name,
        'location': location,
        'wateringSeconds': wateringSeconds,
        'autoWateringTimes': autoWateringTimes,
      },
      'sensor': {'isOnline': isOnline},
    };
  }

  Map<String, Object?> toUpdateMap() {
    return {
      'config/name': name,
      'config/location': location,
      'sensor/isOnline': isOnline,
    };
  }
}