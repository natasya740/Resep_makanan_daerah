import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/api_service.dart';
import '../models/resep_model.dart';
import 'form_tambah_resep_screen.dart';

class ResepSayaScreen extends StatefulWidget {
  const ResepSayaScreen({super.key});

  @override
  State<ResepSayaScreen> createState() => _ResepSayaScreenState();
}

class _ResepSayaScreenState extends State<ResepSayaScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<ResepModel> _allResep = [];
  List<ResepModel> _filteredResep = [];
  bool _isLoading = true;
  String _selectedStatus = 'Semua';
  final List<String> _statusFilters = ['Semua', 'Sedang Diverifikasi', 'Draft'];

  @override
  void initState() {
    super.initState();
    _loadResepSaya();
  }

  Future<void> _loadResepSaya() async {
    setState(() => _isLoading = true);
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final response = await ApiService.get('/resep/saya?t=$timestamp');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List list = data['data'] ?? [];
        _allResep = list.map((e) => ResepModel.fromJson(e)).toList();
        _applyFilter();
      }
    } catch (e) {
      // Handle error silently
    }
    setState(() => _isLoading = false);
  }

  void _applyFilter() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredResep = _allResep.where((r) {
        // Status filter
        if (_selectedStatus == 'Sedang Diverifikasi') {
          if (r.status != 'pending') return false;
        } else if (_selectedStatus == 'Draft') {
          if (r.status != 'draft') return false;
        }
        // Search filter
        if (query.isNotEmpty) {
          return r.namaResep.toLowerCase().contains(query) ||
              r.asalDaerah.toLowerCase().contains(query) ||
              (r.kategori?.namaKategori.toLowerCase().contains(query) ?? false);
        }
        return true;
      }).toList();
    });
  }

  Future<void> _deleteResep(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Hapus Resep', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text('Apakah kamu yakin ingin menghapus resep ini?', style: GoogleFonts.poppins()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal', style: GoogleFonts.poppins(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text('Hapus', style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ApiService.delete('/resep/$id');
        _loadResepSaya();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Resep berhasil dihapus', style: GoogleFonts.poppins(color: Colors.white)),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menghapus resep: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  Future<void> _publishResep(int id) async {
    try {
      await ApiService.postJson('/resep/publish/$id', {});
      _loadResepSaya();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Resep berhasil diajukan! Menunggu persetujuan admin.', style: GoogleFonts.poppins(color: Colors.white)),
            backgroundColor: const Color(0xFFF57C00),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mempublikasikan resep'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Resep Saya', style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('Kelola resep yang kamu buat.', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[500])),
                    ],
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.15), blurRadius: 8, offset: const Offset(0, 2))],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.add, color: Color(0xFFF57C00)),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const FormTambahResepScreen())).then((_) => _loadResepSaya());
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Search
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => _applyFilter(),
                  decoration: InputDecoration(
                    hintText: 'Cari resep saya...',
                    hintStyle: GoogleFonts.poppins(color: Colors.grey, fontSize: 14),
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    filled: true,
                    fillColor: Theme.of(context).cardColor,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Filter Chips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: _statusFilters.map((status) {
                  final isSelected = _selectedStatus == status;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () {
                        setState(() => _selectedStatus = status);
                        _applyFilter();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFFF57C00) : Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: isSelected ? const Color(0xFFF57C00) : Colors.grey.shade300),
                        ),
                        child: Text(
                          status,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                            color: isSelected ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            // Content
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFFF57C00)))
                  : _filteredResep.isEmpty
                      ? _buildEmptyState()
                      : _buildResepList(),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FormTambahResepScreen()),
          );
          _loadResepSaya();
        },
        backgroundColor: const Color(0xFFF57C00),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Illustration
            Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                shape: BoxShape.circle,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(Icons.restaurant_menu, size: 60, color: const Color(0xFFF57C00).withValues(alpha: 0.5)),
                  Positioned(
                    bottom: 20,
                    right: 20,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Color(0xFFF57C00),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.add, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Belum ada resep',
              style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 8),
            Text(
              'Yuk, bagikan resep masakan\ntradisional buatanmu!',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[500], height: 1.5),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FormTambahResepScreen()),
                );
                _loadResepSaya();
              },
              icon: const Icon(Icons.help_outline, size: 18),
              label: Text('Cara Menambahkan Resep', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFF57C00),
                side: const BorderSide(color: Color(0xFFF57C00)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResepList() {
    return RefreshIndicator(
      color: const Color(0xFFF57C00),
      onRefresh: _loadResepSaya,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: _filteredResep.length,
        itemBuilder: (context, index) {
          final resep = _filteredResep[index];
          return _buildResepCard(resep);
        },
      ),
    );
  }

  Widget _buildResepCard(ResepModel resep) {
    // Determine status display
    String statusText = 'Dipublikasikan';
    Color statusColor = const Color(0xFF4CAF50);

    if (resep.status == 'draft') {
      statusText = 'Draft';
      statusColor = Colors.grey;
    } else if (resep.status == 'pending') {
      statusText = 'Sedang Diverifikasi';
      statusColor = Colors.orange;
    } else if (resep.status == 'rejected') {
      statusText = 'Ditolak';
      statusColor = Colors.red;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 8, offset: Offset(0, 4))],
      ),
      child: Row(
        children: [
          // Image
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              bottomLeft: Radius.circular(16),
            ),
            child: SizedBox(
              width: 110,
              height: 110,
              child: resep.fotoUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: resep.fotoUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, a) => Container(color: Colors.grey[200], child: const Center(child: CircularProgressIndicator(strokeWidth: 2))),
                      errorWidget: (_, a, b) => Container(color: Colors.grey[200], child: const Icon(Icons.fastfood, color: Colors.grey)),
                    )
                  : Container(color: Colors.grey[200], child: const Icon(Icons.fastfood, color: Colors.grey, size: 40)),
            ),
          ),
          // Details
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          resep.namaResep,
                          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // 3-dot menu
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert, size: 20, color: Colors.grey),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        onSelected: (val) {
                          switch (val) {
                            case 'edit':
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => FormTambahResepScreen(resepId: resep.id)),
                              ).then((_) => _loadResepSaya());
                              break;
                            case 'hapus':
                              _deleteResep(resep.id);
                              break;
                            case 'publish':
                              _publishResep(resep.id);
                              break;
                          }
                        },
                        itemBuilder: (ctx) => [
                          PopupMenuItem(value: 'edit', child: Text('Edit', style: GoogleFonts.poppins())),
                          PopupMenuItem(value: 'hapus', child: Text('Hapus', style: GoogleFonts.poppins(color: Colors.red))),
                          if (resep.status == 'draft')
                            PopupMenuItem(value: 'publish', child: Text('Kirim ke Admin', style: GoogleFonts.poppins(color: const Color(0xFFF57C00)))),
                        ],
                      ),
                    ],
                  ),
                  Text(
                    resep.kategori?.namaKategori ?? '-',
                    style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
                  ),
                  Text(
                    resep.asalDaerah,
                    style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      statusText,
                      style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: statusColor),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
