import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../providers/resep_provider.dart';
import '../models/kategori_model.dart';

class FormTambahResepScreen extends StatefulWidget {
  final int? resepId; // null = create, non-null = edit

  const FormTambahResepScreen({super.key, this.resepId});

  @override
  State<FormTambahResepScreen> createState() => _FormTambahResepScreenState();
}

class _FormTambahResepScreenState extends State<FormTambahResepScreen> {
  int _currentStep = 0;
  bool _isSubmitting = false;

  // Step 1: Informasi Resep
  final _namaResepController = TextEditingController();
  final _deskripsiController = TextEditingController();
  String? _selectedAsalDaerah;
  KategoriModel? _selectedKategori;
  String? _selectedJenisMasakan;
  XFile? _selectedImage;
  String? _existingImageUrl;

  // Step 2: Bahan
  final List<TextEditingController> _bahanControllers = [TextEditingController()];

  // Step 3: Langkah
  final List<TextEditingController> _langkahControllers = [TextEditingController()];

  // Dropdown data
  List<KategoriModel> _kategoriList = [];
  bool _isLoadingKategori = true;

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

  @override
  void initState() {
    super.initState();
    _loadKategori();
    if (widget.resepId != null) {
      _loadExistingResep();
    }
  }

  @override
  void dispose() {
    _namaResepController.dispose();
    _deskripsiController.dispose();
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
      });
    } catch (e) {
      setState(() => _isLoadingKategori = false);
    }
  }

  Future<void> _loadExistingResep() async {
    try {
      final response = await ApiService.get('/resep/${widget.resepId}');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final resep = data['data'] ?? data;
        setState(() {
          _namaResepController.text = resep['nama_resep'] ?? '';
          _deskripsiController.text = resep['deskripsi'] ?? '';
          _selectedAsalDaerah = resep['asal_daerah'];
          _existingImageUrl = resep['foto'];
          if (resep['kategori'] != null) {
            _selectedKategori = KategoriModel.fromJson(resep['kategori']);
          }
          // Load bahan
          if (resep['bahan'] != null && (resep['bahan'] as List).isNotEmpty) {
            _bahanControllers.clear();
            for (var b in resep['bahan']) {
              _bahanControllers.add(TextEditingController(text: b['nama_bahan'] ?? ''));
            }
          }
          // Load langkah
          if (resep['langkah'] != null && (resep['langkah'] as List).isNotEmpty) {
            _langkahControllers.clear();
            for (var l in resep['langkah']) {
              _langkahControllers.add(TextEditingController(text: l['deskripsi'] ?? ''));
            }
          }
        });
      }
    } catch (e) {
      // Handle error
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1024, imageQuality: 80);
    if (pickedFile != null) {
      setState(() => _selectedImage = pickedFile);
    }
  }

  String? _validateStep1() {
    if (_namaResepController.text.trim().isEmpty) return 'Nama Resep wajib diisi';
    if (_selectedAsalDaerah == null) return 'Asal Daerah wajib dipilih';
    if (_selectedKategori == null) return 'Kategori wajib dipilih';
    if (_deskripsiController.text.trim().isEmpty) return 'Deskripsi wajib diisi';
    if (_selectedImage == null && _existingImageUrl == null) return 'Foto Resep wajib diunggah';
    return null;
  }

  String? _validateStep2() {
    final validBahan = _bahanControllers.where((c) => c.text.trim().isNotEmpty).toList();
    if (validBahan.isEmpty) return 'Minimal 1 bahan harus diisi';
    return null;
  }

  String? _validateStep3() {
    final validLangkah = _langkahControllers.where((c) => c.text.trim().isNotEmpty).toList();
    if (validLangkah.isEmpty) return 'Minimal 1 langkah harus diisi';
    return null;
  }

  void _nextStep() {
    String? error;
    if (_currentStep == 0) error = _validateStep1();
    if (_currentStep == 1) error = _validateStep2();
    if (_currentStep == 2) error = _validateStep3();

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
    setState(() => _currentStep++);
  }

  void _previousStep() {
    if (_currentStep > 0) setState(() => _currentStep--);
  }

  Future<void> _submitResep(String status) async {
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
        'asal_daerah': _selectedAsalDaerah ?? '',
        'kategori_id': _selectedKategori?.id.toString() ?? '',
        'jenis_masakan': _selectedJenisMasakan ?? 'Tradisional',
        'deskripsi': _deskripsiController.text.trim(),
        'status': status,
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

      if (widget.resepId != null) {
        // Edit mode - use PUT
        fields['_method'] = 'PUT';
        final response = await ApiService.multipartPost(
          '/resep/${widget.resepId}',
          fields,
          imageBytes: imageBytes,
          imageFilename: imageFilename,
        );
        final respBody = await response.stream.bytesToString();

        if (!mounted) return;
        if (response.statusCode == 200 || response.statusCode == 201) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Resep berhasil diperbarui!', style: GoogleFonts.poppins(color: Colors.white)),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
          Navigator.pop(context);
        } else {
          final body = json.decode(respBody);
          final msg = body['message'] ?? 'Gagal memperbarui resep';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg), backgroundColor: Colors.red),
          );
        }
      } else {
        // Create mode
        final response = await ApiService.multipartPost(
          '/resep',
          fields,
          imageBytes: imageBytes,
          imageFilename: imageFilename,
        );
        final respBody = await response.stream.bytesToString();

        if (!mounted) return;
        if (response.statusCode == 200 || response.statusCode == 201) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                status == 'draft' ? 'Resep disimpan sebagai Draft' : 'Resep berhasil diajukan! Menunggu persetujuan admin.',
                style: GoogleFonts.poppins(color: Colors.white),
              ),
              backgroundColor: const Color(0xFFF57C00),
              behavior: SnackBarBehavior.floating,
            ),
          );
          Navigator.pop(context);
        } else {
          final body = json.decode(respBody);
          final msg = body['message'] ?? 'Gagal menyimpan resep';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg), backgroundColor: Colors.red),
          );
        }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.resepId != null ? 'Edit Resep' : 'Tambah Resep',
          style: GoogleFonts.poppins(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Stepper indicator
          _buildStepperIndicator(),
          const Divider(height: 1),
          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: _buildStepContent(),
            ),
          ),
          // Bottom buttons
          _buildBottomButtons(),
        ],
      ),
    );
  }

  Widget _buildStepperIndicator() {
    final steps = ['Informasi', 'Bahan', 'Langkah', 'Preview'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(steps.length, (index) {
          final isActive = index == _currentStep;
          final isCompleted = index < _currentStep;
          return Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isActive
                      ? const Color(0xFFF57C00)
                      : isCompleted
                          ? const Color(0xFFF57C00)
                          : Colors.grey[300],
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: isCompleted
                      ? const Icon(Icons.check, color: Colors.white, size: 16)
                      : Text(
                          '${index + 1}',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isActive ? Colors.white : Colors.grey[600],
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                steps[index],
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  color: isActive ? const Color(0xFFF57C00) : Colors.grey[500],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildStep1Informasi();
      case 1:
        return _buildStep2Bahan();
      case 2:
        return _buildStep3Langkah();
      case 3:
        return _buildStep4Preview();
      default:
        return const SizedBox.shrink();
    }
  }

  // ─────────────────── STEP 1: INFORMASI ───────────────────
  Widget _buildStep1Informasi() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Informasi Resep', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text('Lengkapi informasi dasar resepmu', style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[500])),
        const SizedBox(height: 24),

        _buildLabel('Nama Resep'),
        const SizedBox(height: 8),
        _buildInputField(_namaResepController, 'Contoh: Rendang Daging'),
        const SizedBox(height: 20),

        _buildLabel('Asal Daerah'),
        const SizedBox(height: 8),
        _buildDropdownField<String>(
          value: _selectedAsalDaerah,
          hint: 'Contoh: Padang, Sumatera Barat',
          items: _daerahList.map((d) => DropdownMenuItem(value: d, child: Text(d, style: GoogleFonts.poppins(fontSize: 14)))).toList(),
          onChanged: (val) => setState(() => _selectedAsalDaerah = val),
        ),
        const SizedBox(height: 20),

        _buildLabel('Kategori'),
        const SizedBox(height: 8),
        _isLoadingKategori
            ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
            : _buildDropdownField<KategoriModel>(
                value: _selectedKategori,
                hint: 'Pilih kategori',
                items: _kategoriList.map((k) => DropdownMenuItem(value: k, child: Text(k.namaKategori, style: GoogleFonts.poppins(fontSize: 14)))).toList(),
                onChanged: (val) => setState(() => _selectedKategori = val),
              ),
        const SizedBox(height: 20),

        _buildLabel('Jenis Masakan'),
        const SizedBox(height: 8),
        _buildDropdownField<String>(
          value: _selectedJenisMasakan,
          hint: 'Pilih jenis masakan',
          items: _jenisMasakanList.map((j) => DropdownMenuItem(value: j, child: Text(j, style: GoogleFonts.poppins(fontSize: 14)))).toList(),
          onChanged: (val) => setState(() => _selectedJenisMasakan = val),
        ),
        const SizedBox(height: 20),

        _buildLabel('Deskripsi Singkat'),
        const SizedBox(height: 8),
        _buildInputField(_deskripsiController, 'Ceritakan sedikit tentang resep ini...', maxLines: 4, maxLength: 300),
        const SizedBox(height: 20),

        _buildLabel('Foto Resep'),
        const SizedBox(height: 4),
        Text('Tambahkan foto utama resep', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pickImage,
          child: Container(
            width: double.infinity,
            height: 150,
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
            ),
            child: _selectedImage != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: kIsWeb
                        ? Image.network(_selectedImage!.path, fit: BoxFit.cover, width: double.infinity)
                        : Image.file(File(_selectedImage!.path), fit: BoxFit.cover, width: double.infinity),
                  )
                : _existingImageUrl != null && _existingImageUrl!.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(imageUrl: _existingImageUrl!, fit: BoxFit.cover, width: double.infinity),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.image_outlined, size: 40, color: Colors.grey[400]),
                          const SizedBox(height: 8),
                          Text('Pilih Foto', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFFF57C00))),
                          Text('JPG, PNG (Maks. 5MB)', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[400])),
                        ],
                      ),
          ),
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  // ─────────────────── STEP 2: BAHAN ───────────────────
  Widget _buildStep2Bahan() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Bahan-bahan', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text('Tambahkan bahan yang diperlukan', style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[500])),
        const SizedBox(height: 24),

        ...List.generate(_bahanControllers.length, (index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text('${index + 1}', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFFF57C00))),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _bahanControllers[index],
                    decoration: InputDecoration(
                      hintText: 'Contoh: 500gr daging sapi',
                      hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 14),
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
                const SizedBox(width: 8),
                if (_bahanControllers.length > 1)
                  GestureDetector(
                    onTap: () => setState(() => _bahanControllers.removeAt(index)),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.close, size: 18, color: Colors.red.shade400),
                    ),
                  ),
              ],
            ),
          );
        }),

        const SizedBox(height: 12),
        GestureDetector(
          onTap: () => setState(() => _bahanControllers.add(TextEditingController())),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFF57C00), style: BorderStyle.solid),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.add, color: Color(0xFFF57C00), size: 20),
                const SizedBox(width: 8),
                Text('Tambah Bahan', style: GoogleFonts.poppins(color: const Color(0xFFF57C00), fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  // ─────────────────── STEP 3: LANGKAH ───────────────────
  Widget _buildStep3Langkah() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Langkah Memasak', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text('Tambahkan langkah-langkah memasak', style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[500])),
        const SizedBox(height: 24),

        ...List.generate(_langkahControllers.length, (index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  margin: const EdgeInsets.only(top: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF57C00),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text('${index + 1}', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _langkahControllers[index],
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Jelaskan langkah ke-${index + 1}...',
                      hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 14),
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
                const SizedBox(width: 8),
                if (_langkahControllers.length > 1)
                  GestureDetector(
                    onTap: () => setState(() => _langkahControllers.removeAt(index)),
                    child: Container(
                      margin: const EdgeInsets.only(top: 12),
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.close, size: 18, color: Colors.red.shade400),
                    ),
                  ),
              ],
            ),
          );
        }),

        const SizedBox(height: 12),
        GestureDetector(
          onTap: () => setState(() => _langkahControllers.add(TextEditingController())),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFF57C00), style: BorderStyle.solid),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.add, color: Color(0xFFF57C00), size: 20),
                const SizedBox(width: 8),
                Text('Tambah Langkah', style: GoogleFonts.poppins(color: const Color(0xFFF57C00), fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  // ─────────────────── STEP 4: PREVIEW ───────────────────
  Widget _buildStep4Preview() {
    final bahan = _bahanControllers.where((c) => c.text.trim().isNotEmpty).toList();
    final langkah = _langkahControllers.where((c) => c.text.trim().isNotEmpty).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Preview Resep', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text('Periksa seluruh data sebelum disimpan', style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[500])),
        const SizedBox(height: 24),

        // Image preview
        if (_selectedImage != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: kIsWeb
                ? Image.network(_selectedImage!.path, width: double.infinity, height: 200, fit: BoxFit.cover)
                : Image.file(File(_selectedImage!.path), width: double.infinity, height: 200, fit: BoxFit.cover),
          )
        else if (_existingImageUrl != null && _existingImageUrl!.isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: CachedNetworkImage(imageUrl: _existingImageUrl!, width: double.infinity, height: 200, fit: BoxFit.cover),
          ),
        const SizedBox(height: 20),

        _buildPreviewItem('Nama Resep', _namaResepController.text),
        _buildPreviewItem('Asal Daerah', _selectedAsalDaerah ?? '-'),
        _buildPreviewItem('Kategori', _selectedKategori?.namaKategori ?? '-'),
        _buildPreviewItem('Jenis Masakan', _selectedJenisMasakan ?? '-'),
        _buildPreviewItem('Deskripsi', _deskripsiController.text),

        const SizedBox(height: 16),
        Text('Bahan-bahan', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...bahan.asMap().entries.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(color: Color(0xFFF57C00), shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(e.value.text, style: GoogleFonts.poppins(fontSize: 14))),
                ],
              ),
            )),

        const SizedBox(height: 16),
        Text('Langkah Memasak', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...langkah.asMap().entries.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(color: const Color(0xFFF57C00), borderRadius: BorderRadius.circular(6)),
                    child: Center(child: Text('${e.key + 1}', style: GoogleFonts.poppins(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(e.value.text, style: GoogleFonts.poppins(fontSize: 14, height: 1.5))),
                ],
              ),
            )),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildPreviewItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600])),
          ),
          Expanded(
            child: Text(value.isNotEmpty ? value : '-', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  // ─────────────────── BOTTOM BUTTONS ───────────────────
  Widget _buildBottomButtons() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, -4))],
      ),
      child: _currentStep == 3
          ? Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isSubmitting ? null : () => _submitResep('draft'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Color(0xFFF57C00)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text('Simpan Draft', style: GoogleFonts.poppins(color: const Color(0xFFF57C00), fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : () => _submitResep('pending'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF57C00),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text('Kirim Resep', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            )
          : Row(
              children: [
                if (_currentStep > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _previousStep,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('Sebelumnya', style: GoogleFonts.poppins(color: Colors.grey[700], fontWeight: FontWeight.w600)),
                    ),
                  ),
                if (_currentStep > 0) const SizedBox(width: 12),
                Expanded(
                  flex: _currentStep > 0 ? 2 : 1,
                  child: ElevatedButton(
                    onPressed: _nextStep,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF57C00),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Selanjutnya', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  // ─────────────────── REUSABLE WIDGETS ───────────────────
  Widget _buildLabel(String text) {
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

  Widget _buildInputField(TextEditingController controller, String hint, {int maxLines = 1, int? maxLength}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      maxLength: maxLength,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 14),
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

  Widget _buildDropdownField<T>({
    required T? value,
    required String hint,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      hint: Text(hint, style: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 14)),
      items: items,
      onChanged: onChanged,
      icon: const Icon(Icons.keyboard_arrow_down),
      decoration: InputDecoration(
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
}
