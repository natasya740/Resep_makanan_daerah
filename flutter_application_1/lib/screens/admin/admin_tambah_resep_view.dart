import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/admin_provider.dart';
import '../../providers/resep_provider.dart';
import '../../models/kategori_model.dart';
import '../../models/resep_model.dart';

class AdminTambahResepView extends StatefulWidget {
  final ResepModel? resep;
  const AdminTambahResepView({super.key, this.resep});

  @override
  State<AdminTambahResepView> createState() => _AdminTambahResepViewState();
}

class _AdminTambahResepViewState extends State<AdminTambahResepView> {
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  // Controllers
  final _namaResepController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _waktuMemasakController = TextEditingController();
  final _porsiController = TextEditingController();

  // Dropdown values
  String? _selectedAsalDaerah;
  KategoriModel? _selectedKategori;
  String? _selectedJenisMasakan;
  String? _selectedSection;
  String? _selectedTingkatKesulitan;
  XFile? _selectedImage;

  // Dynamic lists
  final List<TextEditingController> _bahanControllers = [TextEditingController()];
  final List<TextEditingController> _langkahControllers = [TextEditingController()];

  // Data lists
  List<KategoriModel> _kategoriList = [];
  bool _isLoadingKategori = true;

  static const _kOrange = Color(0xFFF57C00);

  final List<String> _daerahList = [
    'Aceh', 'Sumatera Utara', 'Sumatera Barat', 'Riau', 'Jambi',
    'Sumatera Selatan', 'Bengkulu', 'Lampung', 'Bangka Belitung',
    'Kepulauan Riau', 'DKI Jakarta', 'Jawa Barat', 'Jawa Tengah',
    'DI Yogyakarta', 'Jawa Timur', 'Banten', 'Bali',
    'Nusa Tenggara Barat', 'Nusa Tenggara Timur', 'Kalimantan Barat',
    'Kalimantan Tengah', 'Kalimantan Selatan', 'Kalimantan Timur',
    'Kalimantan Utara', 'Sulawesi Utara', 'Sulawesi Tengah',
    'Sulawesi Selatan', 'Sulawesi Tenggara', 'Gorontalo',
    'Sulawesi Barat', 'Maluku', 'Maluku Utara', 'Papua', 'Papua Barat',
  ];

  final List<String> _jenisMasakanList = [
    'Tradisional', 'Modern', 'Fusion', 'Internasional',
  ];

  final List<String> _sectionList = ['populer', 'terbaru'];

  final List<String> _tingkatKesulitanList = ['Mudah', 'Sedang', 'Sulit'];

  @override
  void initState() {
    super.initState();
    _loadKategori();
    if (widget.resep != null) {
      final r = widget.resep!;
      _namaResepController.text = r.namaResep;
      _deskripsiController.text = r.deskripsi;
      _waktuMemasakController.text = r.durasi.toString();
      _porsiController.text = r.porsi.toString();
      _selectedAsalDaerah = _daerahList.contains(r.asalDaerah) ? r.asalDaerah : null;
      _selectedJenisMasakan = _jenisMasakanList.contains(r.jenisMasakan) ? r.jenisMasakan : null;
      _selectedSection = _sectionList.contains(r.section) ? r.section : null;
      _selectedTingkatKesulitan = _tingkatKesulitanList.contains(r.tingkatKesulitan) ? r.tingkatKesulitan : null;
      
      if (r.bahan.isNotEmpty) {
        _bahanControllers.clear();
        for (var b in r.bahan) {
          _bahanControllers.add(TextEditingController(text: b.namaBahan));
        }
      }
      
      if (r.langkah.isNotEmpty) {
        _langkahControllers.clear();
        for (var l in r.langkah) {
          _langkahControllers.add(TextEditingController(text: l.deskripsi));
        }
      }
    }
  }

  @override
  void dispose() {
    _namaResepController.dispose();
    _deskripsiController.dispose();
    _waktuMemasakController.dispose();
    _porsiController.dispose();
    for (var c in _bahanControllers) {
      c.dispose();
    }
    for (var c in _langkahControllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadKategori() async {
    try {
      final provider = Provider.of<ResepProvider>(context, listen: false);
      await provider.getKategori();
      setState(() {
        _kategoriList = provider.kategoriList;
        _isLoadingKategori = false;
        if (widget.resep != null && widget.resep!.kategori != null) {
          try {
            _selectedKategori = _kategoriList.firstWhere(
              (k) => k.id == widget.resep!.kategori!.id,
            );
          } catch (e) {
            _selectedKategori = null;
          }
        }
      });
    } catch (e) {
      setState(() => _isLoadingKategori = false);
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1024, imageQuality: 80);
    if (pickedFile != null) {
      setState(() => _selectedImage = pickedFile);
    }
  }

  String? _validateForm() {
    if (_namaResepController.text.trim().isEmpty) return 'Nama Resep wajib diisi';
    if (_selectedAsalDaerah == null) return 'Asal Daerah wajib dipilih';
    if (_selectedKategori == null) return 'Kategori wajib dipilih';
    if (_selectedSection == null) return 'Section wajib dipilih';
    if (_selectedTingkatKesulitan == null) return 'Tingkat Kesulitan wajib dipilih';
    if (_deskripsiController.text.trim().isEmpty) return 'Deskripsi wajib diisi';
    if (_waktuMemasakController.text.trim().isEmpty) return 'Waktu Memasak wajib diisi';
    if (_porsiController.text.trim().isEmpty) return 'Jumlah Porsi wajib diisi';
    if (_selectedImage == null && widget.resep == null) return 'Foto Resep wajib diunggah';

    final validBahan = _bahanControllers.where((c) => c.text.trim().isNotEmpty).toList();
    if (validBahan.isEmpty) return 'Minimal 1 bahan harus diisi';

    final validLangkah = _langkahControllers.where((c) => c.text.trim().isNotEmpty).toList();
    if (validLangkah.isEmpty) return 'Minimal 1 langkah harus diisi';

    return null;
  }

  Future<void> _submitResep() async {
    final error = _validateForm();
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error, style: GoogleFonts.poppins(color: Colors.white)),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final bahan = _bahanControllers
          .where((c) => c.text.trim().isNotEmpty)
          .map((c) => c.text.trim())
          .toList();
      final langkah = _langkahControllers
          .where((c) => c.text.trim().isNotEmpty)
          .map((c) => c.text.trim())
          .toList();

      final fields = <String, String>{
        'nama_resep': _namaResepController.text.trim(),
        'asal_daerah': _selectedAsalDaerah!,
        'kategori_id': _selectedKategori!.id.toString(),
        'jenis_masakan': _selectedJenisMasakan ?? 'Tradisional',
        'section': _selectedSection!,
        'deskripsi': _deskripsiController.text.trim(),
        'waktu_memasak': _waktuMemasakController.text.trim(),
        'porsi': _porsiController.text.trim(),
        'tingkat_kesulitan': _selectedTingkatKesulitan!,
      };

      // Add bahan as indexed fields
      for (int i = 0; i < bahan.length; i++) {
        fields['bahan[$i]'] = bahan[i];
      }
      // Add langkah as indexed fields
      for (int i = 0; i < langkah.length; i++) {
        fields['langkah[$i]'] = langkah[i];
      }

      Uint8List? imageBytes;
      String? imageFilename;
      if (_selectedImage != null) {
        imageBytes = await _selectedImage!.readAsBytes();
        imageFilename = _selectedImage!.name;
      }

      bool success;
      if (widget.resep != null) {
        success = await context.read<AdminProvider>().updateResep(
          id: widget.resep!.id,
          fields: fields,
          imageBytes: imageBytes,
          imageFilename: imageFilename,
        );
      } else {
        success = await context.read<AdminProvider>().createResep(
          fields: fields,
          imageBytes: imageBytes,
          imageFilename: imageFilename,
        );
      }

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.resep != null ? 'Resep berhasil diperbarui!' : 'Resep berhasil ditambahkan!', style: GoogleFonts.poppins(color: Colors.white)),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
        _resetForm();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menambahkan resep', style: GoogleFonts.poppins(color: Colors.white)),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }

    if (mounted) setState(() => _isSubmitting = false);
  }

  void _resetForm() {
    _namaResepController.clear();
    _deskripsiController.clear();
    _waktuMemasakController.clear();
    _porsiController.clear();
    setState(() {
      _selectedAsalDaerah = null;
      _selectedKategori = null;
      _selectedJenisMasakan = null;
      _selectedSection = null;
      _selectedTingkatKesulitan = null;
      _selectedImage = null;
      _bahanControllers.clear();
      _bahanControllers.add(TextEditingController());
      _langkahControllers.clear();
      _langkahControllers.add(TextEditingController());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.resep != null ? 'Edit Resep' : 'Tambah Resep',
          style: GoogleFonts.poppins(
            color: const Color(0xFF2D2D2D),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Foto Resep ──
              _buildSectionTitle('Upload Foto Resep'),
              const SizedBox(height: 8),
              _buildImagePicker(),
              const SizedBox(height: 24),

              // ── Nama Resep ──
              _buildSectionTitle('Nama Resep'),
              const SizedBox(height: 8),
              _buildTextField(_namaResepController, 'Contoh: Rendang Daging'),
              const SizedBox(height: 20),

              // ── Asal Daerah ──
              _buildSectionTitle('Asal Daerah'),
              const SizedBox(height: 8),
              _buildDropdown<String>(
                value: _selectedAsalDaerah,
                hint: 'Pilih asal daerah',
                items: _daerahList.map((d) => DropdownMenuItem(value: d, child: Text(d, style: GoogleFonts.poppins(fontSize: 14)))).toList(),
                onChanged: (val) => setState(() => _selectedAsalDaerah = val),
              ),
              const SizedBox(height: 20),

              // ── Jenis Masakan ──
              _buildSectionTitle('Jenis Masakan'),
              const SizedBox(height: 8),
              _buildDropdown<String>(
                value: _selectedJenisMasakan,
                hint: 'Pilih jenis masakan',
                items: _jenisMasakanList.map((j) => DropdownMenuItem(value: j, child: Text(j, style: GoogleFonts.poppins(fontSize: 14)))).toList(),
                onChanged: (val) => setState(() => _selectedJenisMasakan = val),
              ),
              const SizedBox(height: 20),

              // ── Kategori ──
              _buildSectionTitle('Kategori'),
              const SizedBox(height: 8),
              _isLoadingKategori
                  ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                  : _buildDropdown<KategoriModel>(
                      value: _selectedKategori,
                      hint: 'Pilih kategori',
                      items: _kategoriList.map((k) => DropdownMenuItem(value: k, child: Text(k.namaKategori, style: GoogleFonts.poppins(fontSize: 14)))).toList(),
                      onChanged: (val) => setState(() => _selectedKategori = val),
                    ),
              const SizedBox(height: 20),

              // ── Section (Populer / Terbaru) ──
              _buildSectionTitle('Section'),
              const SizedBox(height: 4),
              Text('Tentukan dimana resep ini akan tampil', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
              const SizedBox(height: 8),
              _buildDropdown<String>(
                value: _selectedSection,
                hint: 'Pilih section',
                items: _sectionList.map((s) => DropdownMenuItem(
                  value: s,
                  child: Row(
                    children: [
                      Icon(
                        s == 'populer' ? Icons.local_fire_department : Icons.access_time,
                        size: 18,
                        color: s == 'populer' ? Colors.red : Colors.blue,
                      ),
                      const SizedBox(width: 8),
                      Text(s[0].toUpperCase() + s.substring(1), style: GoogleFonts.poppins(fontSize: 14)),
                    ],
                  ),
                )).toList(),
                onChanged: (val) => setState(() => _selectedSection = val),
              ),
              const SizedBox(height: 20),

              // ── Deskripsi ──
              _buildSectionTitle('Deskripsi'),
              const SizedBox(height: 8),
              _buildTextField(_deskripsiController, 'Ceritakan tentang resep ini...', maxLines: 4, maxLength: 500),
              const SizedBox(height: 20),

              // ── Waktu Memasak ──
              _buildSectionTitle('Waktu Memasak (menit)'),
              const SizedBox(height: 8),
              _buildTextField(_waktuMemasakController, 'Contoh: 60', keyboardType: TextInputType.number),
              const SizedBox(height: 20),

              // ── Jumlah Porsi ──
              _buildSectionTitle('Jumlah Porsi'),
              const SizedBox(height: 8),
              _buildTextField(_porsiController, 'Contoh: 4', keyboardType: TextInputType.number),
              const SizedBox(height: 20),

              // ── Tingkat Kesulitan ──
              _buildSectionTitle('Tingkat Kesulitan'),
              const SizedBox(height: 8),
              _buildDropdown<String>(
                value: _selectedTingkatKesulitan,
                hint: 'Pilih tingkat kesulitan',
                items: _tingkatKesulitanList.map((t) => DropdownMenuItem(
                  value: t,
                  child: Row(
                    children: [
                      Icon(
                        t == 'Mudah' ? Icons.signal_cellular_alt_1_bar
                            : t == 'Sedang' ? Icons.signal_cellular_alt_2_bar
                            : Icons.signal_cellular_alt,
                        size: 18,
                        color: t == 'Mudah' ? Colors.green
                            : t == 'Sedang' ? Colors.orange
                            : Colors.red,
                      ),
                      const SizedBox(width: 8),
                      Text(t, style: GoogleFonts.poppins(fontSize: 14)),
                    ],
                  ),
                )).toList(),
                onChanged: (val) => setState(() => _selectedTingkatKesulitan = val),
              ),
              const SizedBox(height: 28),

              // ── Bahan-bahan ──
              _buildSectionTitle('Bahan-bahan'),
              const SizedBox(height: 4),
              Text('Tambahkan bahan yang diperlukan', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
              const SizedBox(height: 12),
              _buildDynamicList(
                controllers: _bahanControllers,
                hintPrefix: 'Contoh: 500gr daging sapi',
                addLabel: 'Tambah Bahan',
              ),
              const SizedBox(height: 28),

              // ── Langkah Memasak ──
              _buildSectionTitle('Langkah Memasak'),
              const SizedBox(height: 4),
              Text('Tambahkan langkah-langkah memasak', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
              const SizedBox(height: 12),
              _buildDynamicList(
                controllers: _langkahControllers,
                hintPrefix: 'Jelaskan langkah',
                addLabel: 'Tambah Langkah',
                maxLines: 3,
              ),
              const SizedBox(height: 32),

              // ── Submit Button ──
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitResep,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kOrange,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 2,
                  ),
                  child: _isSubmitting
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.publish, color: Colors.white, size: 20),
                            const SizedBox(width: 8),
                            Text(widget.resep != null ? 'Simpan Perubahan' : 'Publikasikan Resep', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────
  // REUSABLE WIDGETS
  // ─────────────────────────────────────────────────────────────────

  Widget _buildSectionTitle(String text) {
    return RichText(
      text: TextSpan(
        text: text,
        style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
        children: const [
          TextSpan(text: ' *', style: TextStyle(color: Colors.red)),
        ],
      ),
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        width: double.infinity,
        height: 180,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _selectedImage != null ? _kOrange : Colors.grey.shade300,
            width: _selectedImage != null ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: _selectedImage != null
            ? Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: kIsWeb 
                        ? Image.network(_selectedImage!.path, fit: BoxFit.cover, width: double.infinity, height: double.infinity)
                        : Image.file(File(_selectedImage!.path), fit: BoxFit.cover, width: double.infinity, height: double.infinity),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedImage = null),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, color: Colors.white, size: 16),
                      ),
                    ),
                  ),
                ],
              )
            : widget.resep != null && widget.resep!.fotoUrl.isNotEmpty
                ? Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(13),
                        child: CachedNetworkImage(
                          imageUrl: widget.resep!.fotoUrl,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.edit, color: Colors.white, size: 16),
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _kOrange.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.cloud_upload_outlined, size: 36, color: _kOrange),
                  ),
                  const SizedBox(height: 12),
                  Text('Pilih Foto Resep', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: _kOrange)),
                  const SizedBox(height: 4),
                  Text('JPG, PNG (Maks. 5MB)', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[400])),
                ],
              ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, {int maxLines = 1, int? maxLength, TextInputType? keyboardType}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      maxLength: maxLength,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 14),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFF57C00)),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      style: GoogleFonts.poppins(fontSize: 14),
    );
  }

  Widget _buildDropdown<T>({
    required T? value,
    required String hint,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      hint: Text(hint, style: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 14)),
      items: items,
      onChanged: onChanged,
      icon: const Icon(Icons.keyboard_arrow_down),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFF57C00)),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      isExpanded: true,
    );
  }

  Widget _buildDynamicList({
    required List<TextEditingController> controllers,
    required String hintPrefix,
    required String addLabel,
    int maxLines = 1,
  }) {
    return Column(
      children: [
        ...List.generate(controllers.length, (index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: maxLines > 1 ? CrossAxisAlignment.start : CrossAxisAlignment.center,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  margin: maxLines > 1 ? const EdgeInsets.only(top: 12) : EdgeInsets.zero,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text('${index + 1}', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: _kOrange)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: controllers[index],
                    maxLines: maxLines,
                    decoration: InputDecoration(
                      hintText: maxLines > 1 ? '$hintPrefix ke-${index + 1}...' : hintPrefix,
                      hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 14),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFF57C00)),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                    style: GoogleFonts.poppins(fontSize: 14),
                  ),
                ),
                if (controllers.length > 1) ...[
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => setState(() => controllers.removeAt(index)),
                    child: Container(
                      margin: maxLines > 1 ? const EdgeInsets.only(top: 12) : EdgeInsets.zero,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.close, size: 18, color: Colors.red.shade400),
                    ),
                  ),
                ],
              ],
            ),
          );
        }),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => setState(() => controllers.add(TextEditingController())),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(color: _kOrange),
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add, color: _kOrange, size: 20),
                const SizedBox(width: 8),
                Text(addLabel, style: GoogleFonts.poppins(color: _kOrange, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
