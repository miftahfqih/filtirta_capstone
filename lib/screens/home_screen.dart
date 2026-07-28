// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_provider.dart';
import '../models/sensor_data.dart' show FilterData, SensorReading;
import '../utils/app_theme.dart';
import '../widgets/filter_health_gauge.dart';
import '../widgets/sensor_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final data = provider.filterData;

        return Scaffold(
          backgroundColor: AppColors.bgMain,
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: provider.refreshData,
              color: AppColors.primary,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  // App Bar
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Row(
                        children: [
                          // Logo + Title
                          Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [AppColors.primary, AppColors.accent],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.water_drop,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'FILTIRTA',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textPrimary,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                          Spacer(),
                          // Connection status
                          _ConnectionDot(status: provider.connectionStatus),
                          const SizedBox(width: 10),
                          // Refresh button
                          GestureDetector(
                            onTap: provider.refreshData,
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 8,
                                  )
                                ],
                              ),
                              child: provider.isLoading
                                  ? Center(
                                      child: SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    )
                                  : Icon(
                                      Icons.refresh_rounded,
                                      color: AppColors.primary,
                                      size: 18,
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Building Name
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20, 6, 20, 0),
                      child: Text(
                        provider.profile.buildingName,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),

                  // Filter Health Card
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: FilterHealthGauge(
                        score: data.filterHealthScore,
                        status: data.filterHealth,
                        batteryPercent: data.batteryPercent,
                      ),
                    ),
                  ),

                  // Last Update
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20, 10, 20, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Icon(Icons.access_time,
                              size: 12, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            'Update: ${_formatTime(data.lastUpdate)}',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // -------- DATA SECTION (grey when disconnected) --------
                  SliverToBoxAdapter(
                    child: _DataSection(
                      data: data,
                      isConnected: provider.isConnected,
                      connectionStatus: provider.connectionStatus,
                      onConnect: provider.connectToDevice,
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inSeconds < 60) return '${diff.inSeconds}s yang lalu';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m yang lalu';
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

class _ConnectionDot extends StatelessWidget {
  final ConnectionStatus status;

  const _ConnectionDot({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (status) {
      case ConnectionStatus.connected:
        color = AppColors.excellent;
        label = 'Live';
        break;
      case ConnectionStatus.connecting:
        color = AppColors.warning;
        label = '...';
        break;
      case ConnectionStatus.error:
        color = AppColors.danger;
        label = 'Error';
        break;
      default:
        color = AppColors.textSecondary;
        label = 'Demo';
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterEfficiencyBar extends StatelessWidget {
  final double efficiency;

  const _FilterEfficiencyBar({required this.efficiency});

  @override
  Widget build(BuildContext context) {
    final color = SensorHelper.healthColor(efficiency);

    return Container(
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Efisiensi Penyaringan TDS',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Spacer(),
              Text(
                '${efficiency.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: efficiency / 100,
              minHeight: 10,
              backgroundColor: AppColors.bgMain,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            efficiency >= 80
                ? '✅ Filter bekerja optimal'
                : efficiency >= 60
                    ? '⚠️ Filter mulai menurun, pantau berkala'
                    : '🔴 Filter perlu segera diganti',
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}


// ==========================================
// WIDGET: Data Section (grey saat offline)
// ==========================================
class _DataSection extends StatelessWidget {
  final FilterData data;
  final bool isConnected;
  final ConnectionStatus connectionStatus;
  final VoidCallback onConnect;

  const _DataSection({
    required this.data,
    required this.isConnected,
    required this.connectionStatus,
    required this.onConnect,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Konten data sensor — selalu dirender
        ColorFiltered(
          colorFilter: isConnected
              ? const ColorFilter.mode(Colors.transparent, BlendMode.dst)
              : const ColorFilter.matrix([
                  0.2126, 0.7152, 0.0722, 0, 0,
                  0.2126, 0.7152, 0.0722, 0, 0,
                  0.2126, 0.7152, 0.0722, 0, 0,
                  0,      0,      0,      1, 0,
                ]),
          child: _SensorContent(data: data),
        ),

        // Overlay banner "Tidak Terhubung" — hanya saat offline
        if (!isConnected)
          Positioned(
            top: 80,
            left: 20,
            right: 20,
            child: _OfflineBanner(
              status: connectionStatus,
              onConnect: onConnect,
            ),
          ),
      ],
    );
  }
}

// Semua card sensor dalam satu widget
class _SensorContent extends StatelessWidget {
  final FilterData data;

  const _SensorContent({required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // -------- BEFORE FILTER --------
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: SectionHeader(
              title: 'Before Filter',
              badge: 'INPUT FLOW',
              badgeColor: AppColors.warning,
              icon: Icons.input_rounded,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                SensorCard(
                  label: 'PH LEVEL',
                  value: data.before.ph.toStringAsFixed(1),
                  unit: '',
                  statusText: SensorHelper.phLabel(data.before.ph),
                  statusColor: SensorHelper.phColor(data.before.ph),
                  icon: Icons.science_outlined,
                  iconColor: AppColors.phColor,
                ),
                const SizedBox(height: 10),
                SensorCard(
                  label: 'TDS (PPM)',
                  value: data.before.tds.toStringAsFixed(0),
                  unit: 'ppm',
                  statusText: SensorHelper.tdsLabel(data.before.tds),
                  statusColor: SensorHelper.tdsColor(data.before.tds),
                  icon: Icons.grain_rounded,
                  iconColor: AppColors.tdsColor,
                ),
                const SizedBox(height: 10),
                SensorCard(
                  label: 'TURBIDITY',
                  value: data.before.turbidity.toStringAsFixed(1),
                  unit: 'NTU',
                  statusText: SensorHelper.turbidityLabel(data.before.turbidity),
                  statusColor: SensorHelper.turbidityColor(data.before.turbidity),
                  icon: Icons.opacity_rounded,
                  iconColor: AppColors.turbColor,
                ),
              ],
            ),
          ),

          // -------- AFTER FILTER --------
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: SectionHeader(
              title: 'After Filter',
              badge: 'PURIFIED',
              badgeColor: AppColors.excellent,
              icon: Icons.check_circle_outline_rounded,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                SensorCard(
                  label: 'PH LEVEL',
                  value: data.after.ph.toStringAsFixed(1),
                  unit: '',
                  statusText: SensorHelper.phLabel(data.after.ph),
                  statusColor: SensorHelper.phColor(data.after.ph),
                  icon: Icons.science_outlined,
                  iconColor: AppColors.phColor,
                ),
                const SizedBox(height: 10),
                SensorCard(
                  label: 'TDS (PPM)',
                  value: data.after.tds.toStringAsFixed(0),
                  unit: 'ppm',
                  statusText: SensorHelper.tdsLabel(data.after.tds),
                  statusColor: SensorHelper.tdsColor(data.after.tds),
                  icon: Icons.grain_rounded,
                  iconColor: AppColors.tdsColor,
                ),
                const SizedBox(height: 10),
                SensorCard(
                  label: 'TURBIDITY',
                  value: data.after.turbidity.toStringAsFixed(1),
                  unit: 'NTU',
                  statusText: SensorHelper.turbidityLabel(data.after.turbidity),
                  statusColor: SensorHelper.turbidityColor(data.after.turbidity),
                  icon: Icons.opacity_rounded,
                  iconColor: AppColors.turbColor,
                ),
              ],
            ),
          ),

          // -------- FILTER EFFICIENCY --------
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: _FilterEfficiencyBar(efficiency: data.filterEfficiency),
          ),
        ],
      ),
    );
  }
}

// Banner offline dengan tombol reconnect
class _OfflineBanner extends StatelessWidget {
  final ConnectionStatus status;
  final VoidCallback onConnect;

  const _OfflineBanner({required this.status, required this.onConnect});

  @override
  Widget build(BuildContext context) {
    final isConnecting = status == ConnectionStatus.connecting;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isConnecting ? Icons.wifi_find_rounded : Icons.wifi_off_rounded,
            color: isConnecting ? AppColors.warning : Colors.grey.shade400,
            size: 32,
          ),
          const SizedBox(height: 8),
          Text(
            isConnecting ? 'Menghubungkan...' : 'Tidak Terhubung',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isConnecting
                ? 'Sedang mencoba terhubung ke perangkat'
                : 'Data tidak tersedia. Hubungkan ke ESP32 melalui tab Profil → Koneksi',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          if (!isConnecting) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onConnect,
                icon: const Icon(Icons.wifi_rounded, size: 16),
                label: const Text('Coba Hubungkan'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ] else ...[
            const SizedBox(height: 12),
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.warning,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
