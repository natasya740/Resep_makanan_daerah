import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/language_provider.dart';
import '../routes/app_routes.dart';
import 'tambah_resep_screen.dart';
import 'favorit_screen.dart';
import 'home_screen.dart';

// ─────────────────────────────────────────────────────────────
// MAIN PENGATURAN SCREEN
// ─────────────────────────────────────────────────────────────
class PengaturanScreen extends StatefulWidget {
  const PengaturanScreen({super.key});

  @override
  State<PengaturanScreen> createState() => _PengaturanScreenState();
}

class _PengaturanScreenState extends State<PengaturanScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuthProvider>(context, listen: false).refreshProfile();
    });
  }

  void _showLanguageSheet() {
    final languageProvider = context.read<LanguageProvider>();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setModalState) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(languageProvider.translate('Pilih Bahasa'), style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ...['Indonesia', 'English'].map((lang) => InkWell(
                    onTap: () {
                      languageProvider.setLanguage(lang);
                      Navigator.pop(ctx2);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                      child: Row(
                        children: [
                          Icon(
                            languageProvider.language == lang ? Icons.radio_button_checked : Icons.radio_button_off,
                            color: languageProvider.language == lang ? const Color(0xFFF57C00) : Colors.grey,
                          ),
                          const SizedBox(width: 12),
                          Text(lang, style: GoogleFonts.poppins(fontSize: 15)),
                        ],
                      ),
                    ),
                  )),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  void _showThemeSheet() {
    final themeProvider = context.read<ThemeProvider>();
    final languageProvider = context.read<LanguageProvider>();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setModalState) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(languageProvider.translate('Pilih Tema'), style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ...['Terang', 'Gelap', 'Mengikuti Sistem'].map((theme) => InkWell(
                    onTap: () {
                      themeProvider.setTheme(theme);
                      Navigator.pop(ctx2);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                      child: Row(
                        children: [
                          Icon(
                            themeProvider.themeString == theme ? Icons.radio_button_checked : Icons.radio_button_off,
                            color: themeProvider.themeString == theme ? const Color(0xFFF57C00) : Colors.grey,
                          ),
                          const SizedBox(width: 12),
                          Text(languageProvider.translate(theme), style: GoogleFonts.poppins(fontSize: 15)),
                        ],
                      ),
                    ),
                  )),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }



  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Konfirmasi Logout', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text('Apakah Anda yakin ingin keluar dari akun?', style: GoogleFonts.poppins()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: GoogleFonts.poppins(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<AuthProvider>().logout();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Keluar', style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = context.watch<LanguageProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final authProvider = context.watch<AuthProvider>();
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor ?? Colors.white,
        elevation: 0,
        title: Text(languageProvider.translate('Pengaturan'), style: GoogleFonts.poppins(color: Theme.of(context).textTheme.bodyLarge?.color, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            // Header Profil
            Consumer<AuthProvider>(
              builder: (ctx, auth, _) {
                final user = auth.user;
                return GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const DetailProfilScreen()),
                  ),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      border: Border.all(color: Theme.of(context).dividerColor.withOpacity(0.1)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        _buildAvatar(user?.foto, user?.name ?? 'U', 35),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.name ?? 'Memuat...',
                                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge?.color),
                              ),
                              Text(
                                user?.email ?? '',
                                style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: Color(0xFF444444)),
                      ],
                    ),
                  ),
                );
              },
            ),
            
            // Section AKUN
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              child: Text(languageProvider.translate('AKUN'), style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey)),
            ),
            _buildListTile(
              context,
              icon: Icons.person_outline,
              title: languageProvider.translate('Pengaturan Profil'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DetailProfilScreen())),
            ),
            _buildListTile(
              context,
              icon: Icons.edit_outlined,
              title: languageProvider.translate('Edit Profil'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfilScreen(initialIndex: 0))),
            ),
            _buildListTile(
              context,
              icon: Icons.lock_outline,
              title: languageProvider.translate('Ubah Password'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfilScreen(initialIndex: 1))),
              showDivider: false,
            ),
            
            // Section PREFERENSI
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              child: Text(languageProvider.translate('PREFERENSI'), style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey)),
            ),
            _buildListTile(
              context,
              icon: Icons.language,
              title: languageProvider.translate('Bahasa'),
              trailingText: languageProvider.translate(languageProvider.language),
              onTap: _showLanguageSheet,
            ),
            _buildListTile(
              context,
              icon: Icons.dark_mode_outlined,
              title: languageProvider.translate('Tema'),
              trailingText: languageProvider.translate(themeProvider.themeString),
              onTap: _showThemeSheet,
              showDivider: false,
            ),
            
            // Section RESEP
            if (authProvider.user?.role != 'admin') ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                child: Text(languageProvider.translate('RESEP'), style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey)),
              ),
              _buildListTile(
                context,
                icon: Icons.menu_book_outlined,
                title: languageProvider.translate('Resep Saya'),
                onTap: () {
                  final homeState = context.findAncestorStateOfType<HomeScreenState>();
                  if (homeState != null) {
                    homeState.switchToTab(3); // 3 is Resep Saya tab index
                  }
                },
              ),
              _buildListTile(
                context,
                icon: Icons.favorite_border,
                title: languageProvider.translate('Favorite Saya'),
                onTap: () {
                  final homeState = context.findAncestorStateOfType<HomeScreenState>();
                  if (homeState != null) {
                    homeState.switchToTab(2); // 2 is Favorit tab index
                  }
                },
                showDivider: false,
              ),
            ],
            
            // Section LAINNYA
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              child: Text(languageProvider.translate('LAINNYA'), style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey)),
            ),
            _buildListTile(
              context,
              icon: Icons.logout,
              title: languageProvider.translate('Keluar'),
              iconColor: Colors.red,
              textColor: Colors.red,
              onTap: () => _handleLogout(context),
              showDivider: false,
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildListTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool showDivider = true,
    String? trailingText,
    Color? iconColor,
    Color? textColor,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            color: Theme.of(context).cardColor,
            child: Row(
              children: [
                Icon(icon, color: iconColor ?? Theme.of(context).iconTheme.color ?? const Color(0xFF444444), size: 24),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(title, style: GoogleFonts.poppins(fontSize: 16, color: textColor ?? Theme.of(context).textTheme.bodyLarge?.color)),
                ),
                if (trailingText != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Text(
                      trailingText,
                      style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey),
                    ),
                  ),
                Icon(Icons.chevron_right, color: Theme.of(context).iconTheme.color ?? const Color(0xFF444444), size: 24),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(height: 1, indent: 20, endIndent: 20, color: Theme.of(context).dividerColor.withOpacity(0.1)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// HELPER: Avatar Widget
// ─────────────────────────────────────────────────────────────
Widget _buildAvatar(String? fotoUrl, String name, double radius) {
  if (fotoUrl != null && fotoUrl.isNotEmpty) {
    return CircleAvatar(
      radius: radius,
      backgroundImage: CachedNetworkImageProvider(fotoUrl),
    );
  }
  return CircleAvatar(
    radius: radius,
    backgroundColor: const Color(0xFFF57C00),
    child: Text(
      name.isNotEmpty ? name[0].toUpperCase() : 'U',
      style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: radius * 0.7),
    ),
  );
}

// ─────────────────────────────────────────────────────────────
// DETAIL PROFIL SCREEN
// ─────────────────────────────────────────────────────────────
class DetailProfilScreen extends StatelessWidget {
  const DetailProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Profil Saya', style: GoogleFonts.poppins(color: Colors.black87, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Consumer<AuthProvider>(
        builder: (ctx, auth, _) {
          final user = auth.user;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 16),
                // Avatar besar
                _buildAvatar(user?.foto, user?.name ?? 'U', 50),
                const SizedBox(height: 16),
                Text(user?.name ?? '-', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold)),
                Text(user?.email ?? '-', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600])),
                const SizedBox(height: 32),
                // Info card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 2))],
                  ),
                  child: Column(
                    children: [
                      _buildInfoRow(Icons.person, 'Nama', user?.name ?? 'Belum diisi'),
                      const Divider(height: 24),
                      _buildInfoRow(Icons.email_outlined, 'Email', user?.email ?? 'Belum diisi'),
                      const Divider(height: 24),
                      _buildInfoRow(Icons.phone_outlined, 'Nomor HP', user?.phone?.isNotEmpty == true ? user!.phone! : 'Belum diisi'),
                      const Divider(height: 24),
                      _buildInfoRow(Icons.wc_outlined, 'Jenis Kelamin', user?.gender?.isNotEmpty == true ? user!.gender! : 'Belum diisi'),
                      const Divider(height: 24),
                      _buildInfoRow(Icons.calendar_today_outlined, 'Tanggal Lahir', user?.birthDate?.isNotEmpty == true ? user!.birthDate! : 'Belum diisi'),
                      const Divider(height: 24),
                      _buildInfoRow(Icons.home_outlined, 'Alamat', user?.address?.isNotEmpty == true ? user!.address! : 'Belum diisi'),
                      const Divider(height: 24),
                      _buildInfoRow(Icons.location_city_outlined, 'Kota', user?.city?.isNotEmpty == true ? user!.city! : 'Belum diisi'),
                      const Divider(height: 24),
                      _buildInfoRow(Icons.map_outlined, 'Provinsi', user?.province?.isNotEmpty == true ? user!.province! : 'Belum diisi'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const EditProfilScreen()),
                    ),
                    icon: const Icon(Icons.edit_outlined),
                    label: Text('Edit Profil', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF57C00),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFF57C00), size: 22),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
            Text(value, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w500)),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// EDIT PROFIL SCREEN
// ─────────────────────────────────────────────────────────────
class EditProfilScreen extends StatefulWidget {
  final int initialIndex;
  const EditProfilScreen({super.key, this.initialIndex = 0});

  @override
  State<EditProfilScreen> createState() => _EditProfilScreenState();
}

class _EditProfilScreenState extends State<EditProfilScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _provinceController = TextEditingController();
  String? _selectedGender;
  
  final _currentPassController = TextEditingController();
  final _newPassController = TextEditingController();
  final _confirmPassController = TextEditingController();
  File? _selectedImage;
  bool _isLoading = false;
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: widget.initialIndex);
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    _nameController.text = user?.name ?? '';
    _phoneController.text = user?.phone ?? '';
    _birthDateController.text = user?.birthDate ?? '';
    _addressController.text = user?.address ?? '';
    _cityController.text = user?.city ?? '';
    _provinceController.text = user?.province ?? '';
    _selectedGender = user?.gender;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _birthDateController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _provinceController.dispose();
    _currentPassController.dispose();
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, maxWidth: 512, imageQuality: 80);
    if (file != null) setState(() => _selectedImage = File(file.path));
  }

  Future<void> _saveProfile() async {
    if (_nameController.text.trim().isEmpty) {
      _showSnack('Nama tidak boleh kosong', Colors.red);
      return;
    }
    setState(() => _isLoading = true);
    final result = await Provider.of<AuthProvider>(context, listen: false).updateProfile(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      gender: _selectedGender,
      birthDate: _birthDateController.text.trim(),
      address: _addressController.text.trim(),
      city: _cityController.text.trim(),
      province: _provinceController.text.trim(),
      filePath: _selectedImage?.path,
    );
    setState(() => _isLoading = false);
    if (result['success'] == true) {
      _showSnack('Profil berhasil diperbarui!', Colors.green);
    } else {
      _showSnack(result['message'] ?? 'Gagal', Colors.red);
    }
  }

  Future<void> _savePassword() async {
    if (_currentPassController.text.isEmpty || _newPassController.text.isEmpty) {
      _showSnack('Semua field password wajib diisi', Colors.red);
      return;
    }
    if (_newPassController.text != _confirmPassController.text) {
      _showSnack('Password baru tidak cocok', Colors.red);
      return;
    }
    setState(() => _isLoading = true);
    final result = await Provider.of<AuthProvider>(context, listen: false).updatePassword(
      currentPassword: _currentPassController.text,
      newPassword: _newPassController.text,
      confirmPassword: _confirmPassController.text,
    );
    setState(() => _isLoading = false);
    if (result['success'] == true) {
      _showSnack('Password berhasil diubah!', Colors.green);
      _currentPassController.clear();
      _newPassController.clear();
      _confirmPassController.clear();
    } else {
      _showSnack(result['message'] ?? 'Gagal', Colors.red);
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.poppins(color: Colors.white)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Edit Profil', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.black87)),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFFF57C00),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFFF57C00),
          labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'Data Profil'),
            Tab(text: 'Ganti Password'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Data Profil
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _pickImage,
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      _selectedImage != null
                          ? CircleAvatar(radius: 52, backgroundImage: FileImage(_selectedImage!))
                          : _buildAvatar(user?.foto, user?.name ?? 'U', 52),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(color: Color(0xFFF57C00), shape: BoxShape.circle),
                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text('Ketuk untuk ganti foto', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
                const SizedBox(height: 32),
                _buildInputField('Nama Lengkap', _nameController, Icons.person_outline),
                const SizedBox(height: 16),
                _buildInputField('Nomor HP', _phoneController, Icons.phone_outlined, keyboardType: TextInputType.phone),
                const SizedBox(height: 16),
                _buildDropdownField('Jenis Kelamin', _selectedGender, ['Laki-laki', 'Perempuan'], (val) {
                  setState(() => _selectedGender = val);
                }, Icons.wc_outlined),
                const SizedBox(height: 16),
                _buildDateField(context, 'Tanggal Lahir', _birthDateController),
                const SizedBox(height: 16),
                _buildInputField('Alamat', _addressController, Icons.home_outlined, maxLines: 3),
                const SizedBox(height: 16),
                _buildInputField('Kota', _cityController, Icons.location_city_outlined),
                const SizedBox(height: 16),
                _buildInputField('Provinsi', _provinceController, Icons.map_outlined),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF57C00),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: _isLoading
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text('Simpan Perubahan', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),

          // Tab 2: Ganti Password
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 16),
                _buildPasswordField('Password Saat Ini', _currentPassController, _obscureCurrent,
                    () => setState(() => _obscureCurrent = !_obscureCurrent)),
                const SizedBox(height: 16),
                _buildPasswordField('Password Baru', _newPassController, _obscureNew,
                    () => setState(() => _obscureNew = !_obscureNew)),
                const SizedBox(height: 16),
                _buildPasswordField('Konfirmasi Password Baru', _confirmPassController, _obscureConfirm,
                    () => setState(() => _obscureConfirm = !_obscureConfirm)),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _savePassword,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF57C00),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: _isLoading
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text('Ganti Password', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller, IconData icon, {TextInputType? keyboardType, int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey[700])),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            prefixIcon: maxLines == 1 ? Icon(icon, color: Colors.grey) : Padding(padding: const EdgeInsets.only(bottom: 40), child: Icon(icon, color: Colors.grey)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade300)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade300)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFF57C00))),
            contentPadding: EdgeInsets.symmetric(vertical: maxLines == 1 ? 14 : 16, horizontal: 16),
            filled: true,
            fillColor: Colors.white,
          ),
          style: GoogleFonts.poppins(fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildDropdownField(String label, String? value, List<String> items, Function(String?) onChanged, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey[700])),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: items.contains(value) ? value : null,
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: GoogleFonts.poppins(fontSize: 14)))).toList(),
          onChanged: onChanged,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: Colors.grey),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade300)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade300)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFF57C00))),
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            filled: true,
            fillColor: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildDateField(BuildContext context, String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey[700])),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          readOnly: true,
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(1900),
              lastDate: DateTime.now(),
            );
            if (date != null) {
              controller.text = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
            }
          },
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.calendar_today_outlined, color: Colors.grey),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade300)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade300)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFF57C00))),
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            filled: true,
            fillColor: Colors.white,
          ),
          style: GoogleFonts.poppins(fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildPasswordField(String label, TextEditingController controller, bool obscure, VoidCallback toggle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey[700])),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscure,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.lock_outline, color: Colors.grey),
            suffixIcon: IconButton(icon: Icon(obscure ? Icons.visibility_off : Icons.visibility, color: Colors.grey), onPressed: toggle),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade300)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade300)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFF57C00))),
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            filled: true,
            fillColor: Colors.white,
          ),
          style: GoogleFonts.poppins(fontSize: 14),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// TENTANG APLIKASI SCREEN
// ─────────────────────────────────────────────────────────────
class TentangAplikasiScreen extends StatelessWidget {
  const TentangAplikasiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Tentang Aplikasi', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.black87)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Logo
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(Icons.restaurant_menu, size: 56, color: Color(0xFFF57C00)),
            ),
            const SizedBox(height: 20),
            Text('Resep Nusantara', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('Versi 1.0.0', style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFFF57C00), fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 2))],
              ),
              child: Text(
                'Resep Nusantara adalah aplikasi berbagi resep masakan tradisional Indonesia yang menghubungkan pecinta kuliner untuk berbagi, menemukan, dan melestarikan kekayaan kuliner Nusantara.',
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[700], height: 1.7),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 2))],
              ),
              child: Column(
                children: [
                  _buildInfoRow2('Developer', 'Tim Resep Nusantara'),
                  const Divider(height: 24),
                  _buildInfoRow2('Universitas', 'Universitas Nusantara'),
                  const Divider(height: 24),
                  _buildInfoRow2('Teknologi', 'Flutter + Laravel 12'),
                  const Divider(height: 24),
                  _buildInfoRow2('Copyright', '© 2025 Resep Nusantara'),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow2(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600])),
        Text(value, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// BANTUAN & KONTAK SCREEN
// ─────────────────────────────────────────────────────────────
class BantuanScreen extends StatelessWidget {
  const BantuanScreen({super.key});

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Bantuan & Kontak', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.black87)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('FAQ', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 12),
            _buildFAQ('Bagaimana cara menambahkan resep?',
                'Ketuk tombol Tambah (+) di bagian tengah bawah layar, isi formulir langkah demi langkah, lalu pilih Publikasikan atau Simpan Draft.'),
            _buildFAQ('Bagaimana cara menyimpan resep favorit?',
                'Ketuk ikon hati pada kartu resep yang ingin kamu simpan. Resep akan tersimpan di halaman Favorit.'),
            _buildFAQ('Mengapa resep saya tidak muncul di Beranda?',
                'Pastikan kamu memilih "Publikasikan Resep" saat menyimpan. Resep berstatus Draft tidak muncul di Beranda.'),
            _buildFAQ('Bagaimana cara mengubah profil?',
                'Buka Pengaturan → Edit Profil. Kamu bisa mengubah nama dan foto profil.'),
            const SizedBox(height: 24),
            Text('Kontak Kami', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 2))],
              ),
              child: Column(
                children: [
                  _buildContactTile(
                    Icons.email_outlined,
                    const Color(0xFF2196F3),
                    'Email Developer',
                    'resepnusantara@gmail.com',
                    () => _launchUrl('mailto:resepnusantara@gmail.com'),
                  ),
                  const Divider(height: 1, indent: 72, endIndent: 16),
                  _buildContactTile(
                    Icons.chat_outlined,
                    const Color(0xFF4CAF50),
                    'WhatsApp',
                    '+62 812-3456-7890',
                    () => _launchUrl('https://wa.me/6281234567890'),
                  ),
                  const Divider(height: 1, indent: 72, endIndent: 16),
                  _buildContactTile(
                    Icons.language,
                    const Color(0xFFF57C00),
                    'Website',
                    'www.resepnusantara.id',
                    () => _launchUrl('https://www.resepnusantara.id'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQ(String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: ExpansionTile(
        title: Text(question, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
        iconColor: const Color(0xFFF57C00),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(answer, style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600], height: 1.6)),
          ),
        ],
      ),
    );
  }

  Widget _buildContactTile(IconData icon, Color color, String title, String subtitle, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
                  Text(subtitle, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
                ],
              ),
            ),
            const Icon(Icons.open_in_new, color: Colors.grey, size: 18),
          ],
        ),
      ),
    );
  }
}
