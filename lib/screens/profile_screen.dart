// lib/screens/profile_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_provider.dart';
import '../models/sensor_data.dart' show BuildingProfile;
import '../utils/app_theme.dart';
import 'wifi_settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _buildingNameCtrl;
  late TextEditingController _addressCtrl;
  late TextEditingController _contactNameCtrl;
  late TextEditingController _telegramChatIdCtrl;
  bool _notifTelegram = false;
  bool _isSaving = false;
  bool _isTesting = false;

  @override
  void initState() {
    super.initState();
    final profile = context.read<AppProvider>().profile;
    _buildingNameCtrl = TextEditingController(text: profile.buildingName);
    _addressCtrl = TextEditingController(text: profile.address);
    _contactNameCtrl = TextEditingController(text: profile.contactName);
    _telegramChatIdCtrl = TextEditingController(text: profile.telegramChatId);
    _notifTelegram = profile.notifTelegram;
  }

  @override
  void dispose() {
    _buildingNameCtrl.dispose();
    _addressCtrl.dispose();
    _contactNameCtrl.dispose();
    _telegramChatIdCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final newProfile = BuildingProfile(
      buildingName: _buildingNameCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      contactName: _contactNameCtrl.text.trim(),
      telegramChatId: _telegramChatIdCtrl.text.trim(),
      notifTelegram: _notifTelegram,
    );

    await context.read<AppProvider>().saveProfile(newProfile);
    setState(() => _isSaving = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Profil berhasil disimpan'),
          backgroundColor: AppColors.excellent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  Future<void> _testTelegram() async {
    setState(() => _isTesting = true);
    final success = await context.read<AppProvider>().testTelegram();
    setState(() => _isTesting = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success
              ? '✅ Pesan Telegram terkirim!'
              : '❌ Gagal kirim. Cek Chat ID kamu'),
          backgroundColor: success ? AppColors.excellent : AppColors.danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    const Text(
                      'Profil',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const WifiSettingsScreen(),
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.wifi_rounded,
                                color: AppColors.primary, size: 18),
                            SizedBox(width: 6),
                            Text(
                              'Koneksi',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // ---- INFORMASI GEDUNG ----
                      _SectionTitle(
                          title: 'Informasi Gedung',
                          icon: Icons.apartment_rounded),
                      const SizedBox(height: 14),
                      _buildField(
                        controller: _buildingNameCtrl,
                        label: 'Nama Gedung / Asrama',
                        hint: 'cth: Asrama Putra Blok A',
                        icon: Icons.home_work_outlined,
                        validator: (v) =>
                            v!.isEmpty ? 'Nama gedung wajib diisi' : null,
                      ),
                      const SizedBox(height: 12),
                      _buildField(
                        controller: _addressCtrl,
                        label: 'Alamat',
                        hint: 'Jl. Contoh No.1, Kota...',
                        icon: Icons.location_on_outlined,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 12),
                      _buildField(
                        controller: _contactNameCtrl,
                        label: 'Nama Penanggung Jawab',
                        hint: 'cth: Budi Santoso',
                        icon: Icons.person_outline_rounded,
                      ),

                      const SizedBox(height: 24),

                      // ---- NOTIFIKASI TELEGRAM ----
                      _SectionTitle(
                          title: 'Notifikasi Telegram',
                          icon: Icons.notifications_outlined),
                      const SizedBox(height: 6),
                      const Text(
                        'Dapatkan peringatan otomatis ketika kualitas air '
                        'tidak normal atau baterai lemah.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Toggle notifikasi
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color:
                                    const Color(0xFF229ED9).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.send_rounded,
                                color: Color(0xFF229ED9),
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'Aktifkan Notifikasi Telegram',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Switch.adaptive(
                              value: _notifTelegram,
                              onChanged: (v) =>
                                  setState(() => _notifTelegram = v),
                              activeColor: AppColors.primary,
                            ),
                          ],
                        ),
                      ),

                      // Bagian konfigurasi Telegram (hanya tampil jika aktif)
                      if (_notifTelegram) ...[
                        const SizedBox(height: 12),

                        // Info bot & cara mendapatkan Chat ID
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF229ED9).withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF229ED9).withOpacity(0.2),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.smart_toy_rounded,
                                      color: Color(0xFF229ED9), size: 16),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Bot: @FILTIRTA_bot',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.excellent
                                          .withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text(
                                      'Sudah tersedia',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.excellent,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              const Divider(height: 1),
                              const SizedBox(height: 10),
                              const Text(
                                '📖 Cara mendapatkan Chat ID kamu:',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                '1. Buka Telegram, cari @FILTIRTA_bot\n'
                                '2. Tap START atau ketik /start\n'
                                '3. Ketik /myid — bot akan membalas\n'
                                '   dengan Chat ID kamu\n'
                                '4. Salin angka tersebut ke kolom di bawah',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                  height: 1.7,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),
                        _buildField(
                          controller: _telegramChatIdCtrl,
                          label: 'Chat ID Telegram Kamu',
                          hint: 'cth: 123456789',
                          icon: Icons.tag_rounded,
                        ),
                        const SizedBox(height: 14),

                        // Tombol test
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _isTesting ? null : _testTelegram,
                            icon: _isTesting
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  )
                                : const Icon(Icons.send_rounded, size: 18),
                            label: Text(
                                _isTesting ? 'Mengirim...' : 'Test Kirim Pesan'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF229ED9),
                              side: const BorderSide(
                                  color: Color(0xFF229ED9), width: 1.5),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 13),
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 28),

                      // Tombol Simpan
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _saveProfile,
                          child: _isSaving
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Simpan Profil'),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Credit Section
                      const _CreditSection(),

                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 20),
        hintStyle: const TextStyle(
            color: AppColors.textSecondary, fontSize: 13),
      ),
    );
  }
}

// ==========================================
// Widget: Section Title
// ==========================================
class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 18),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

// ==========================================
// Widget: Credit Section
// ==========================================
class _CreditSection extends StatelessWidget {
  const _CreditSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.bgMain,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          const _FacultyLogo(),
          const SizedBox(height: 14),
          Container(height: 1, color: Colors.grey.shade200),
          const SizedBox(height: 14),
          const Text(
            'Prodi S1 Teknik Elektro',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: 0.2,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          const Text(
            'PPT 4  ·  IUI  ·  Kelompok 2',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
              letterSpacing: 0.3,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ==========================================
// Widget: Faculty Logo
// ==========================================
class _FacultyLogo extends StatelessWidget {
  const _FacultyLogo();

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/logo_fakultas.png',
      height: 72,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: 64,
          width: 64,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.08),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.primary.withOpacity(0.2),
              width: 1.5,
            ),
          ),
          child: Icon(
            Icons.school_rounded,
            color: AppColors.primary.withOpacity(0.5),
            size: 28,
          ),
        );
      },
    );
  }
}
