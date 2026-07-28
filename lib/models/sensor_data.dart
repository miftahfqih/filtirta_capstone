// lib/models/sensor_data.dart

class SensorReading {
  final double ph;
  final double tds;
  final double turbidity;
  final DateTime timestamp;

  SensorReading({
    required this.ph,
    required this.tds,
    required this.turbidity,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory SensorReading.fromJson(Map<String, dynamic> json) {
    return SensorReading(
      ph: (json['ph'] as num).toDouble(),
      tds: (json['tds'] as num).toDouble(),
      turbidity: (json['turbidity'] as num).toDouble(),
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'ph': ph,
        'tds': tds,
        'turbidity': turbidity,
        'timestamp': timestamp.toIso8601String(),
      };

  SensorReading copyWith({double? ph, double? tds, double? turbidity}) {
    return SensorReading(
      ph: ph ?? this.ph,
      tds: tds ?? this.tds,
      turbidity: turbidity ?? this.turbidity,
      timestamp: timestamp,
    );
  }
}

class FilterData {
  final SensorReading before;
  final SensorReading after;
  final double batteryPercent;
  final double batteryVoltage;
  final bool isConnected;
  final DateTime lastUpdate;

  FilterData({
    required this.before,
    required this.after,
    required this.batteryPercent,
    required this.batteryVoltage,
    this.isConnected = false,
    DateTime? lastUpdate,
  }) : lastUpdate = lastUpdate ?? DateTime.now();

  factory FilterData.fromJson(Map<String, dynamic> json) {
    return FilterData(
      before: SensorReading.fromJson(json['set1'] ?? json['before'] ?? {}),
      after: SensorReading.fromJson(json['set2'] ?? json['after'] ?? {}),
      batteryPercent: (json['battery_percent'] as num?)?.toDouble() ?? 0.0,
      batteryVoltage: (json['battery_voltage'] as num?)?.toDouble() ?? 0.0,
      isConnected: json['connected'] as bool? ?? true,
      lastUpdate: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
    );
  }

  // Data dummy untuk preview / offline
  factory FilterData.demo() {
    return FilterData(
      before: SensorReading(ph: 6.4, tds: 240, turbidity: 1.8),
      after: SensorReading(ph: 7.2, tds: 45, turbidity: 0.2),
      batteryPercent: 85,
      batteryVoltage: 4.8,
      isConnected: false,
    );
  }

  double get filterEfficiency {
    if (before.tds == 0) return 0;
    return ((before.tds - after.tds) / before.tds * 100).clamp(0, 100);
  }

  String get filterHealth {
    final eff = filterEfficiency;
    if (eff >= 80) return 'Optimal';
    if (eff >= 60) return 'Baik';
    if (eff >= 40) return 'Menurun';
    return 'Perlu Ganti';
  }

  double get filterHealthScore {
    // Gabungkan efisiensi TDS, pH improvement, turbidity improvement
    double tdsScore = filterEfficiency;
    double phScore = (after.ph >= 6.5 && after.ph <= 8.5) ? 100.0 : 50.0;
    double turbScore = before.turbidity > 0
        ? ((before.turbidity - after.turbidity) / before.turbidity * 100)
            .clamp(0, 100)
        : 100.0;

    return ((tdsScore + phScore + turbScore) / 3).clamp(0, 100);
  }
}

// Model Profil Gedung
class BuildingProfile {
  final String buildingName;
  final String address;
  final String contactName;
  final String telegramChatId;
  final bool notifTelegram;

  BuildingProfile({
    this.buildingName = 'Asrama Mahasiswa',
    this.address = '',
    this.contactName = '',
    this.telegramChatId = '',
    this.notifTelegram = false,
  });

  factory BuildingProfile.fromJson(Map<String, dynamic> json) {
    return BuildingProfile(
      buildingName: json['building_name'] ?? 'Asrama Mahasiswa',
      address: json['address'] ?? '',
      contactName: json['contact_name'] ?? '',
      telegramChatId: json['telegram_chat_id'] ?? '',
      notifTelegram: json['notif_telegram'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'building_name': buildingName,
        'address': address,
        'contact_name': contactName,
        'telegram_chat_id': telegramChatId,
        'notif_telegram': notifTelegram,
      };

  BuildingProfile copyWith({
    String? buildingName,
    String? address,
    String? contactName,
    String? telegramChatId,
    bool? notifTelegram,
  }) {
    return BuildingProfile(
      buildingName: buildingName ?? this.buildingName,
      address: address ?? this.address,
      contactName: contactName ?? this.contactName,
      telegramChatId: telegramChatId ?? this.telegramChatId,
      notifTelegram: notifTelegram ?? this.notifTelegram,
    );
  }
}

// Model Konfigurasi WiFi/ESP
class DeviceConfig {
  final String espIpAddress;
  final int espPort;
  final bool autoConnect;
  final int refreshInterval; // detik

  DeviceConfig({
    this.espIpAddress = '192.168.1.100',
    this.espPort = 80,
    this.autoConnect = true,
    this.refreshInterval = 2,
  });

  factory DeviceConfig.fromJson(Map<String, dynamic> json) {
    return DeviceConfig(
      espIpAddress: json['esp_ip'] ?? '192.168.1.100',
      espPort: json['esp_port'] ?? 80,
      autoConnect: json['auto_connect'] ?? true,
      refreshInterval: json['refresh_interval'] ?? 2,
    );
  }

  Map<String, dynamic> toJson() => {
        'esp_ip': espIpAddress,
        'esp_port': espPort,
        'auto_connect': autoConnect,
        'refresh_interval': refreshInterval,
      };

  String get wsUrl => 'ws://$espIpAddress:$espPort/ws';
  String get httpUrl => 'http://$espIpAddress:$espPort/data';
}
