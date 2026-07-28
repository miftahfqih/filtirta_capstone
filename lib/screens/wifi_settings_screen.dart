// lib/screens/wifi_settings_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_provider.dart';
import '../models/sensor_data.dart';
import '../utils/app_theme.dart';

class WifiSettingsScreen extends StatefulWidget {
  const WifiSettingsScreen({super.key});

  @override
  State<WifiSettingsScreen> createState() => _WifiSettingsScreenState();
}

class _WifiSettingsScreenState extends State<WifiSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _ipCtrl;
  late TextEditingController _portCtrl;
  late TextEditingController _intervalCtrl;
  bool _autoConnect = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final config = context.read<AppProvider>().deviceConfig;
    _ipCtrl = TextEditingController(text: config.espIpAddress);
    _portCtrl = TextEditingController(text: config.espPort.toString());
    _intervalCtrl =
        TextEditingController(text: config.refreshInterval.toString());
    _autoConnect = config.autoConnect;
  }

  @override
  void dispose() {
    _ipCtrl.dispose();
    _portCtrl.dispose();
    _intervalCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final newConfig = DeviceConfig(
      espIpAddress: _ipCtrl.text.trim(),
      espPort: int.tryParse(_portCtrl.text) ?? 80,
      autoConnect: _autoConnect,
      refreshInterval: int.tryParse(_intervalCtrl.text) ?? 2,
    );

    await context.read<AppProvider>().saveDeviceConfig(newConfig);
    setState(() => _isSaving = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Konfigurasi disimpan'),
          backgroundColor: AppColors.excellent,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: AppBar(
        title: Text('Koneksi Perangkat'),
        backgroundColor: AppColors.bgMain,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status Card
              _StatusCard(
                status: provider.connectionStatus,
                message: provider.connectionMessage,
              ),

              const SizedBox(height: 24),

              // ESP Config
              const _SectionLabel(
                  label: 'Konfigurasi ESP32 / Arduino',
                  icon: Icons.developer_board_rounded),
              const SizedBox(height: 14),

              // Diagram koneksi sederhana
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: AppColors.primary.withOpacity(0.15)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _DeviceChip(
                        label: 'Smartphone',
                        icon: Icons.phone_android_rounded),
                    const _ArrowDivider(),
                    _DeviceChip(
                        label: 'WiFi Router', icon: Icons.router_rounded),
                    const _ArrowDivider(),
                    _DeviceChip(
                        label: 'ESP32',
                        icon: Icons.developer_board_rounded),
                  ],
                ),
              ),

              const SizedBox(height: 6),
              Text(
                '⚡ Pastikan smartphone dan ESP32 terhubung ke WiFi yang sama.',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 16),

              // IP Address
              TextFormField(
                controller: _ipCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'IP wajib diisi';
                  final parts = v.split('.');
                  if (parts.length != 4) return 'Format IP tidak valid';
                  return null;
                },
                decoration: const InputDecoration(
                  labelText: 'IP Address ESP32',
                  hintText: '192.168.1.100',
                  prefixIcon: Icon(Icons.lan_outlined,
                      color: AppColors.textSecondary, size: 20),
                  helperText:
                      'Cek IP ESP32 di Serial Monitor saat pertama menyala',
                ),
              ),
              const SizedBox(height: 12),

              // Port
              TextFormField(
                controller: _portCtrl,
                keyboardType: TextInputType.number,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Port HTTP',
                  hintText: '80',
                  prefixIcon: Icon(Icons.settings_ethernet_rounded,
                      color: AppColors.textSecondary, size: 20),
                  helperText: 'Biasanya port 80 (default HTTP)',
                ),
              ),
              const SizedBox(height: 12),

              // Refresh interval
              TextFormField(
                controller: _intervalCtrl,
                keyboardType: TextInputType.number,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary),
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  if (n == null || n < 1 || n > 60) {
                    return 'Masukkan 1-60 detik';
                  }
                  return null;
                },
                decoration: const InputDecoration(
                  labelText: 'Interval Refresh (detik)',
                  hintText: '2',
                  prefixIcon: Icon(Icons.timer_outlined,
                      color: AppColors.textSecondary, size: 20),
                  helperText: 'Seberapa sering data diperbarui (1-60 detik)',
                ),
              ),
              const SizedBox(height: 12),

              // Auto Connect toggle
              Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.wifi_protected_setup_rounded,
                        color: AppColors.textSecondary, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Auto Connect',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            'Hubungkan otomatis saat aplikasi dibuka',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: _autoConnect,
                      onChanged: (v) => setState(() => _autoConnect = v),
                      activeColor: AppColors.primary,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Endpoint info
              Container(
                padding: EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.bgMain,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '📡 ESP32 harus menyediakan endpoint:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _EndpointRow(
                        method: 'GET',
                        path: '/data',
                        desc: 'JSON data semua sensor'),
                    const SizedBox(height: 4),
                    Text(
                      'Format JSON yang diharapkan:',
                      style: TextStyle(
                          fontSize: 11, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.bgDark,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '{\n'
                        '  "set1": {"ph":6.4,"tds":240,"turbidity":1.8},\n'
                        '  "set2": {"ph":7.2,"tds":45,"turbidity":0.2},\n'
                        '  "battery_percent": 85,\n'
                        '  "battery_voltage": 4.8\n'
                        '}',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF7DD3FC),
                          fontFamily: 'monospace',
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: provider.connectionStatus ==
                              ConnectionStatus.connected
                          ? provider.disconnectDevice
                          : provider.connectToDevice,
                      icon: Icon(
                        provider.connectionStatus == ConnectionStatus.connected
                            ? Icons.wifi_off_rounded
                            : Icons.wifi_rounded,
                        size: 18,
                      ),
                      label: Text(
                        provider.connectionStatus == ConnectionStatus.connected
                            ? 'Putuskan'
                            : 'Hubungkan',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        padding: EdgeInsets.symmetric(vertical: 13),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isSaving ? null : _save,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : Icon(Icons.save_rounded, size: 18),
                      label: Text(_isSaving ? 'Menyimpan...' : 'Simpan'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final ConnectionStatus status;
  final String message;

  const _StatusCard({required this.status, required this.message});

  @override
  Widget build(BuildContext context) {
    Color color;
    IconData icon;
    switch (status) {
      case ConnectionStatus.connected:
        color = AppColors.excellent;
        icon = Icons.wifi_rounded;
        break;
      case ConnectionStatus.connecting:
        color = AppColors.warning;
        icon = Icons.wifi_find_rounded;
        break;
      case ConnectionStatus.error:
        color = AppColors.danger;
        icon = Icons.wifi_off_rounded;
        break;
      default:
        color = AppColors.textSecondary;
        icon = Icons.wifi_off_rounded;
    }

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _statusLabel(status),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(ConnectionStatus s) {
    switch (s) {
      case ConnectionStatus.connected:
        return '🟢 Terhubung';
      case ConnectionStatus.connecting:
        return '🟡 Menghubungkan...';
      case ConnectionStatus.error:
        return '🔴 Gagal Terhubung';
      default:
        return '⚫ Tidak Terhubung';
    }
  }
}

class _DeviceChip extends StatelessWidget {
  final String label;
  final IconData icon;

  const _DeviceChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _ArrowDivider extends StatelessWidget {
  const _ArrowDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8),
      child: Icon(Icons.arrow_forward_rounded,
          color: AppColors.textSecondary, size: 18),
    );
  }
}

class _EndpointRow extends StatelessWidget {
  final String method;
  final String path;
  final String desc;

  const _EndpointRow(
      {required this.method, required this.path, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.excellent.withOpacity(0.15),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            method,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.excellent,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          path,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
            fontFamily: 'monospace',
          ),
        ),
        const SizedBox(width: 8),
        Text(
          desc,
          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final IconData icon;

  const _SectionLabel({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 18),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
