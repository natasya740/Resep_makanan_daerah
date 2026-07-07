import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:provider/provider.dart';
import '../providers/favorit_provider.dart';
import '../models/resep_model.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  int? _resepId;
  ResepModel? _resep;
  List<ResepModel> _resepLainnya = [];
  bool _isLoading = true;
  String _error = '';

  static const _kOrange = Color(0xFFFF6B35);
  static const _kCream = Color(0xFFFFF8F0);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_resepId == null) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args != null) {
        if (args is int) {
          _resepId = args;
        } else if (args is Map<String, dynamic> && args.containsKey('id')) {
          _resepId = args['id'] as int?;
        }
        if (_resepId != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _loadDetail();
          });
        }
      }
    }
  }

  Future<void> _loadDetail() async {
    if (_resepId == null) return;
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final response = await ApiService.get('/resep/$_resepId');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final resep = ResepModel.fromJson(data['data'] ?? data);

        // Load resep lainnya (dari populer)
        List<ResepModel> lainnya = [];
        try {
          final respLain = await ApiService.get('/resep/populer');
          if (respLain.statusCode == 200) {
            final dataLain = json.decode(respLain.body);
            final list = (dataLain['data'] as List?)
                ?.map((e) => ResepModel.fromJson(e))
                .where((r) => r.id != _resepId)
                .take(4)
                .toList() ?? [];
            lainnya = list;
          }
        } catch (_) {}

        setState(() {
          _resep = resep;
          _resepLainnya = lainnya;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Gagal memuat detail resep (${response.statusCode})';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Terjadi kesalahan: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    if (_resep == null) return;
    try {
      final favProvider = Provider.of<FavoritProvider>(context, listen: false);
      final isFav = favProvider.isFavorite(_resep!.id);
      final success = await favProvider.toggleFavorit(_resep!);
      
      if (success) {
        if (mounted) {
          if (isFav) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Dihapus dari favorit'),
                backgroundColor: Colors.red,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('✓ Ditambahkan ke favorit'),
                backgroundColor: Colors.green,
              ),
            );
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gagal mengubah favorit')),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengubah favorit')),
        );
      }
    }
  }

  void _shareRecipe() {
    if (_resep == null) return;
    final text = '🍽️ Resep ${_resep!.namaResep} khas ${_resep!.asalDaerah}\n\n${_resep!.deskripsi}\n\n#ResepNusantara';
    // ignore: deprecated_member_use
    Share.share(text);
  }

  String _formatDate(String dateString) {
    if (dateString.isEmpty) return '';
    try {
      final date = DateTime.parse(dateString);
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (_) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kCream,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const SafeArea(
        child: Center(child: CircularProgressIndicator(color: _kOrange)),
      );
    }

    if (_error.isNotEmpty) {
      return SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 60, color: Colors.grey),
              const SizedBox(height: 16),
              Text('Gagal memuat resep', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(_error, style: GoogleFonts.poppins(color: Colors.grey, fontSize: 12), textAlign: TextAlign.center),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _loadDetail,
                icon: const Icon(Icons.refresh),
                label: Text('Coba Lagi', style: GoogleFonts.poppins()),
                style: ElevatedButton.styleFrom(backgroundColor: _kOrange, foregroundColor: Colors.white),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Kembali', style: GoogleFonts.poppins(color: _kOrange)),
              ),
            ],
          ),
        ),
      );
    }

    if (_resep == null) {
      return const SafeArea(child: Center(child: Text('Resep tidak ditemukan')));
    }

    final resep = _resep!;
    final isFavorite = context.watch<FavoritProvider>().isFavorite(resep.id);

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // Hero Image + AppBar
        SliverAppBar(
          expandedHeight: 310,
          pinned: true,
          backgroundColor: Colors.white,
          elevation: 0,
          leading: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.arrow_back_ios_new, color: Colors.black87, size: 18),
              ),
            ),
          ),
          actions: [
            // Favorit button
            GestureDetector(
              onTap: _toggleFavorite,
              child: Container(
                margin: const EdgeInsets.only(right: 4),
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (Widget child, Animation<double> animation) {
                    return ScaleTransition(scale: animation, child: child);
                  },
                  child: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    key: ValueKey<bool>(isFavorite),
                    color: isFavorite ? Colors.red : Colors.grey[400],
                    size: 22,
                  ),
                ),
              ),
            ),
            // Share button
            GestureDetector(
              onTap: _shareRecipe,
              child: Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.share_outlined, color: Colors.black87, size: 22),
              ),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: Hero(
              tag: 'resep_image_${resep.id}',
              child: CachedNetworkImage(
                imageUrl: resep.fotoUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: const Color(0xFFFFE0CC),
                  child: const Center(child: CircularProgressIndicator(color: _kOrange)),
                ),
                errorWidget: (context, url, error) {
                  return Container(
                    color: const Color(0xFFFFE0CC),
                    child: const Icon(Icons.fastfood, size: 80, color: _kOrange),
                  );
                },
              ),
            ),
          ),
        ),

        // Content
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildMainInfo(resep),
              _buildQuickStats(resep),
              if (resep.bahan.isNotEmpty) _buildBahan(resep),
              if (resep.langkah.isNotEmpty) _buildLangkah(resep),
              if (_resepLainnya.isNotEmpty) _buildResepLainnya(),
              _buildUlasanPengguna(resep),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMainInfo(ResepModel resep) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Kategori chip
              if (resep.kategori != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  margin: const EdgeInsets.only(bottom: 10, right: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE0CC),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    resep.kategori!.namaKategori,
                    style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: _kOrange),
                  ),
                ),
              // Section badge
              if (resep.section.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: resep.section == 'populer' ? Colors.red.shade50 : resep.section == 'terbaru' ? Colors.blue.shade50 : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: resep.section == 'populer' ? Colors.red.shade200 : resep.section == 'terbaru' ? Colors.blue.shade200 : Colors.grey.shade300,
                    ),
                  ),
                  child: Text(
                    resep.section.toUpperCase(),
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: resep.section == 'populer' ? Colors.red : resep.section == 'terbaru' ? Colors.blue : Colors.grey,
                    ),
                  ),
                ),
            ],
          ),
          // Nama Resep
          Text(
            resep.namaResep,
            style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 10),
          // Asal daerah
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 16, color: _kOrange),
              const SizedBox(width: 4),
              Text(resep.asalDaerah, style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[700])),
              const Spacer(),
              if (resep.createdAt.isNotEmpty)
                Text(_formatDate(resep.createdAt), style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
            ],
          ),
          if (resep.pembuat.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFFFE0CC),
                  radius: 14,
                  child: const Icon(Icons.person, size: 16, color: _kOrange),
                ),
                const SizedBox(width: 8),
                Text(resep.pembuat, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
              ],
            ),
          ],
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),
          // Jenis Masakan
          if (resep.jenisMasakan != null && resep.jenisMasakan!.isNotEmpty) ...[
            Row(
              children: [
                const Icon(Icons.restaurant_menu, size: 16, color: _kOrange),
                const SizedBox(width: 8),
                Text('Jenis Masakan:', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                Text(resep.jenisMasakan!, style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[700])),
              ],
            ),
            const SizedBox(height: 12),
          ],
          // Deskripsi
          Text('Tentang Resep', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            resep.deskripsi,
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87, height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(ResepModel resep) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Row(
        children: [
          _buildStatItem(Icons.timer_outlined, '${resep.durasi} menit', 'Waktu'),
          _buildDivider(),
          _buildStatItem(Icons.restaurant_outlined, '${resep.porsi} porsi', 'Porsi'),
          _buildDivider(),
          _buildStatItem(
            _getDifficultyIcon(resep.tingkatKesulitan),
            resep.tingkatKesulitan,
            'Kesulitan',
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(color: Color(0xFFFFE0CC), shape: BoxShape.circle),
            child: Icon(icon, color: _kOrange, size: 22),
          ),
          const SizedBox(height: 6),
          Text(value, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
          Text(label, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildDivider() => Container(
    height: 50, width: 1, color: Colors.grey[200],
  );

  IconData _getDifficultyIcon(String level) {
    switch (level.toLowerCase()) {
      case 'mudah': return Icons.signal_cellular_alt_1_bar;
      case 'sedang': return Icons.signal_cellular_alt_2_bar;
      case 'sulit': return Icons.signal_cellular_alt;
      default: return Icons.signal_cellular_alt_2_bar;
    }
  }

  Widget _buildBahan(ResepModel resep) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.kitchen_outlined, color: _kOrange, size: 22),
              const SizedBox(width: 8),
              Text('Bahan-Bahan', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE0CC),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('${resep.bahan.length} bahan', style: GoogleFonts.poppins(fontSize: 12, color: _kOrange, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...resep.bahan.asMap().entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(Icons.check, size: 14, color: Colors.green[700]),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      entry.value.namaBahan,
                      style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87, height: 1.4),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildLangkah(ResepModel resep) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.format_list_numbered, color: _kOrange, size: 22),
              const SizedBox(width: 8),
              Text('Langkah Memasak', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 20),
          ...resep.langkah.asMap().entries.map((entry) {
            final i = entry.key;
            final langkah = entry.value;
            final isLast = i == resep.langkah.length - 1;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Step number
                    Container(
                      width: 34,
                      height: 34,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [_kOrange, Color(0xFFE55A20)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${langkah.urutan}',
                          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Langkah ${langkah.urutan}',
                            style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: _kOrange),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            langkah.deskripsi,
                            style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87, height: 1.6),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (!isLast)
                  Padding(
                    padding: const EdgeInsets.only(left: 17, top: 12, bottom: 12),
                    child: Container(width: 2, height: 24, color: Colors.grey[200]),
                  ),
                if (isLast) const SizedBox(height: 4),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildResepLainnya() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: Row(
            children: [
              Text('Resep Lainnya', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
              const Spacer(),
            ],
          ),
        ),
        SizedBox(
          height: 220,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _resepLainnya.length,
            itemBuilder: (context, index) {
              final r = _resepLainnya[index];
              return GestureDetector(
                onTap: () => Navigator.pushReplacementNamed(context, AppRoutes.detail, arguments: r.id),
                child: Container(
                  width: 155,
                  margin: const EdgeInsets.only(right: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.07), blurRadius: 8, offset: const Offset(0, 3))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
                        child: Hero(
                          tag: 'other_resep_${r.id}',
                          child: CachedNetworkImage(
                            imageUrl: r.fotoUrl,
                            height: 120,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            placeholder: (c, u) => Container(color: const Color(0xFFFFE0CC), height: 120),
                            errorWidget: (c, u, e) {
                              return Container(
                                color: const Color(0xFFFFE0CC),
                                height: 120,
                                child: const Icon(Icons.fastfood, color: _kOrange),
                              );
                            },
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.namaResep, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 3),
                            Text(r.asalDaerah, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[500]), maxLines: 1, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildUlasanPengguna(ResepModel resep) {
    int totalRating = 0;
    int countValid = 0;
    for (var k in resep.komentar) {
      if (k.rating > 0) {
        totalRating += k.rating;
        countValid++;
      }
    }
    double avgRating = countValid > 0 ? (totalRating / countValid) : 0.0;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.star_rounded, color: _kOrange, size: 24),
              const SizedBox(width: 8),
              Text('Ulasan Pengguna', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          if (resep.komentar.isEmpty)
            _buildEmptyUlasan()
          else
            ...[
              // Rata-rata rating
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  if (countValid > 0) ...[
                    const Icon(Icons.star_rounded, color: Colors.amber, size: 28),
                    const SizedBox(width: 4),
                    Text(
                      avgRating.toStringAsFixed(1),
                      style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '(${resep.komentar.length} Ulasan)',
                      style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ] else
                    Text('Belum ada penilaian', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600], fontStyle: FontStyle.italic)),
                  
                  const Spacer(),
                  ElevatedButton(
                    onPressed: _showUlasanBottomSheet,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kOrange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                    child: Text('Tulis Ulasan', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Divider(height: 1),
              const SizedBox(height: 20),
              // List komentar
              ...resep.komentar.map((k) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (k.rating > 0)
                            Row(
                              children: List.generate(5, (index) => Icon(
                                Icons.star_rounded,
                                size: 16,
                                color: index < k.rating ? Colors.amber : Colors.grey[300],
                              )),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
                              child: Text('Tanpa Rating', style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey[700])),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 12,
                            backgroundColor: const Color(0xFFFFE0CC),
                            child: const Icon(Icons.person, size: 14, color: _kOrange),
                          ),
                          const SizedBox(width: 8),
                          Text(k.namaUser, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
                          const Spacer(),
                          Text(_formatDate(k.waktu), style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[500])),
                        ],
                      ),
                      if (k.komentar.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text('"${k.komentar}"', style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87, fontStyle: FontStyle.italic)),
                      ],
                    ],
                  ),
                );
              }),
            ]
        ],
      ),
    );
  }

  Widget _buildEmptyUlasan() {
    return Column(
      children: [
        const Icon(Icons.chat_bubble_outline, size: 40, color: Colors.grey),
        const SizedBox(height: 12),
        Text('Belum ada ulasan.', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold)),
        Text('Jadilah yang pertama memberikan ulasan.', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600])),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _showUlasanBottomSheet,
            style: ElevatedButton.styleFrom(
              backgroundColor: _kOrange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('Tulis Ulasan', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    );
  }

  void _showUlasanBottomSheet() {
    int selectedRating = 0;
    final TextEditingController komentarController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tulis Ulasan', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    // Rating
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(5, (index) {
                          return GestureDetector(
                            onTap: () {
                              setModalState(() {
                                selectedRating = index + 1;
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: Icon(
                                Icons.star_rounded,
                                size: 40,
                                color: index < selectedRating ? Colors.amber : Colors.grey[300],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Komentar
                    TextField(
                      controller: komentarController,
                      maxLines: 4,
                      style: GoogleFonts.poppins(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: "Tuliskan pengalaman memasak resep ini...",
                        hintStyle: GoogleFonts.poppins(color: Colors.grey[400]),
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Buttons
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => Navigator.pop(context),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text('Batal', style: GoogleFonts.poppins(color: Colors.grey[600], fontWeight: FontWeight.w600)),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              final text = komentarController.text.trim();
                              if (selectedRating == 0 && text.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Silakan isi rating atau komentar terlebih dahulu.', style: GoogleFonts.poppins()),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                                return;
                              }

                              Navigator.pop(context); // Close bottom sheet
                              
                              try {
                                final Map<String, dynamic> body = {
                                  'resep_id': _resepId,
                                };
                                if (selectedRating > 0) body['rating'] = selectedRating;
                                if (text.isNotEmpty) body['komentar'] = text;

                                final response = await ApiService.postJson('/komentar', body);
                                if (!context.mounted) return;
                                if (response.statusCode == 201) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Terima kasih atas ulasannya.', style: GoogleFonts.poppins()),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                    _loadDetail(); // Refresh
                                  }
                                } else {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Gagal mengirim ulasan')),
                                    );
                                  }
                                }
                              } catch (_) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Terjadi kesalahan')),
                                  );
                                }
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _kOrange,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text('Kirim Ulasan', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
