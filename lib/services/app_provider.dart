// lib/services/app_provider.dart

import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sensor_data.dart';

// Bot token FILTIRTA (sudah ditetapkan)
const String _kBotToken = '8909026016:AAEejUB_yEu-C3IebqNAD8OlV6X5djqKll0';

enum ConnectionStatus { disconnected, connecting, connected, error }

class AppProvider extends ChangeNotifier {
  FilterData _filterData = FilterData.demo();
  BuildingProfile _profile = BuildingProfile();
  DeviceConfig _deviceConfig = DeviceConfig();
  ConnectionStatus _connectionStatus = ConnectionStatus.disconnected;
  String _connectionMessage = 'Belum terhubung ke perangkat';
  Timer? _pollTimer;
  bool _isLoading = false;
  List<FilterData> _history = [];

  // Getters
  FilterData get filterData => _filterData;
  BuildingProfile get profile => _profile;
  DeviceConfig get deviceConfig => _deviceConfig;
  ConnectionStatus get connectionStatus => _connectionStatus;
  String get connectionMessage => _connectionMessage;
  bool get isLoading => _isLoading;
  bool get isConnected => _connectionStatus == ConnectionStatus.connected;
  List<FilterData> get history => _history;

  AppProvider() {
    _loadPreferences();
  }

  // ==========================================
  // LOAD & SAVE PREFERENCES
  // ==========================================
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    final profileJson = prefs.getString('building_profile');
    if (profileJson != null) {
      _profile = BuildingProfile.fromJson(jsonDecode(profileJson));
    }

    final deviceJson = prefs.getString('device_config');
    if (deviceJson != null) {
      _deviceConfig = DeviceConfig.fromJson(jsonDecode(deviceJson));
    }

    notifyListeners();

    if (_deviceConfig.autoConnect) {
      connectToDevice();
    }
  }

  Future<void> saveProfile(BuildingProfile profile) async {
    _profile = profile;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('building_profile', jsonEncode(profile.toJson()));
    notifyListeners();
  }

  Future<void> saveDeviceConfig(DeviceConfig config) async {
    _deviceConfig = config;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('device_config', jsonEncode(config.toJson()));
    notifyListeners();
  }

  // ==========================================
  // KONEKSI KE ESP VIA HTTP POLLING
  // ==========================================
  Future<void> connectToDevice() async {
    _setConnectionStatus(ConnectionStatus.connecting, 'Menghubungkan ke perangkat...');
    _pollTimer?.cancel();

    await _fetchData(); // Coba sekali dulu

    if (_connectionStatus == ConnectionStatus.connected) {
      // Mulai polling sesuai interval
      _pollTimer = Timer.periodic(
        Duration(seconds: _deviceConfig.refreshInterval),
        (_) => _fetchData(),
      );
    }
  }

  Future<void> _fetchData() async {
    try {
      final response = await http
          .get(Uri.parse(_deviceConfig.httpUrl))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final newData = FilterData.fromJson(json);
        _filterData = newData;
        _history.insert(0, newData);
        if (_history.length > 100) _history.removeLast();
        _setConnectionStatus(ConnectionStatus.connected, 'Terhubung ke ESP32');
        
        // Cek notifikasi Telegram
        if (_profile.notifTelegram) {
          _checkAndNotify(newData);
        }
      } else {
        _setConnectionStatus(ConnectionStatus.error, 'Error: HTTP ${response.statusCode}');
      }
    } catch (e) {
      _setConnectionStatus(
          ConnectionStatus.error, 'Gagal terhubung: Periksa IP dan WiFi');
    }
  }

  void disconnectDevice() {
    _pollTimer?.cancel();
    _setConnectionStatus(ConnectionStatus.disconnected, 'Koneksi diputus');
  }

  void _setConnectionStatus(ConnectionStatus status, String message) {
    _connectionStatus = status;
    _connectionMessage = message;
    notifyListeners();
  }

  // Refresh manual
  Future<void> refreshData() async {
    _isLoading = true;
    notifyListeners();
    await _fetchData();
    _isLoading = false;
    notifyListeners();
  }

  // ==========================================
  // NOTIFIKASI TELEGRAM
  // ==========================================
  Future<void> _checkAndNotify(FilterData data) async {
    if (_kBotToken.isEmpty || _profile.telegramChatId.isEmpty) return;

    List<String> alerts = [];

    // Cek pH setelah filter
    if (data.after.ph < 6.5 || data.after.ph > 8.5) {
      alerts.add('⚠️ pH air tidak normal: ${data.after.ph.toStringAsFixed(1)}');
    }
    // Cek TDS setelah filter
    if (data.after.tds > 500) {
      alerts.add('⚠️ TDS terlalu tinggi: ${data.after.tds.toStringAsFixed(0)} ppm');
    }
    // Cek turbidity
    if (data.after.turbidity > 5) {
      alerts.add('⚠️ Kekeruhan tinggi: ${data.after.turbidity.toStringAsFixed(1)} NTU');
    }
    // Cek baterai
    if (data.batteryPercent < 20) {
      alerts.add('🔋 Baterai lemah: ${data.batteryPercent.toStringAsFixed(0)}%');
    }

    if (alerts.isNotEmpty) {
      await sendTelegramMessage(
        '🚨 *FILTIRTA Alert - ${_profile.buildingName}*\n\n${alerts.join('\n')}\n\n_${DateTime.now().toString().substring(0, 16)}_',
      );
    }
  }

  Future<bool> sendTelegramMessage(String message) async {
    if (_kBotToken.isEmpty || _profile.telegramChatId.isEmpty) {
      return false;
    }
    try {
      final url =
          'https://api.telegram.org/bot${_kBotToken}/sendMessage';
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'chat_id': _profile.telegramChatId,
          'text': message,
          'parse_mode': 'Markdown',
        }),
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // Test koneksi Telegram
  Future<bool> testTelegram() async {
    return await sendTelegramMessage(
      '✅ *FILTIRTA* - Notifikasi berhasil dikonfigurasi!\n\nGedung: ${_profile.buildingName}',
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }
}
