import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../providers/favorit_provider.dart';
import '../models/resep_model.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';

class ListResepScreen extends StatefulWidget {
  final String title;
  final String type; // 'populer' or 'terbaru'

  const ListResepScreen({
    super.key,
    required this.title,
    required this.type,
  });

  @override
  State<ListResepScreen> createState() => _ListResepScreenState();
}

class _ListResepScreenState extends State<ListResepScreen> {
  List<ResepModel> _allResep = [];
  List<ResepModel> _filteredResep = [];
  bool _isLoading = true;
  String _error = '';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  static const _kOrange = Color(0xFFFF6B35);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      if (widget.type == 'populer') {
        final response = await ApiService.get('/resep/populer');
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final List rawList = data['data'] ?? [];
          final list = rawList.map((e) => ResepModel.fromJson(e)).toList();
          setState(() {
            _allResep = list;
            _filteredResep = list;
            _isLoading = false;
          });
        } else {
          setState(() {
            _error = 'Gagal memuat data. Status: ${response.statusCode}';
            _isLoading = false;
          });
        }
      } else {
        // Fetch both to filter out popular from latest
        final responseTerbaru = await ApiService.get('/resep/terbaru');
        final responsePopuler = await ApiService.get('/resep/populer');
        
        if (responseTerbaru.statusCode == 200) {
          final dataTerbaru = json.decode(responseTerbaru.body);
          final List rawListTerbaru = dataTerbaru['data'] ?? [];
          final listTerbaru = rawListTerbaru.map((e) => ResepModel.fromJson(e)).toList();
          
          List<ResepModel> listPopuler = [];
          if (responsePopuler.statusCode == 200) {
            final dataPopuler = json.decode(responsePopuler.body);
            final List rawListPopuler = dataPopuler['data'] ?? [];
            listPopuler = rawListPopuler.map((e) => ResepModel.fromJson(e)).toList();
          }
          
          final populerIds = listPopuler.map((e) => e.id).toSet();
          final filteredTerbaru = listTerbaru.where((e) => !populerIds.contains(e.id)).toList();
          
          setState(() {
            _allResep = filteredTerbaru;
            _filteredResep = filteredTerbaru;
            _isLoading = false;
          });
        } else {
          setState(() {
            _error = 'Gagal memuat data. Status: ${responseTerbaru.statusCode}';
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      setState(() {
        _error = 'Terjadi kesalahan: $e';
        _isLoading = false;
      });
    }
  }

  void _onSearch(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredResep = _allResep;
      } else {
        final q = query.toLowerCase();
        _filteredResep = _allResep.where((r) {
          return r.namaResep.toLowerCase().contains(q) ||
              r.asalDaerah.toLowerCase().contains(q) ||
              (r.kategori?.namaKategori ?? '').toLowerCase().contains(q);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchBar(),
            if (!_isLoading && _error.isEmpty) _buildResultCount(),
            const SizedBox(height: 8),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 12, 20, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Text(
              widget.title,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
          // Badge type label
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: widget.type == 'populer'
                  ? const Color(0xFFFFE0CC)
                  : const Color(0xFFCCF0FF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(
                  widget.type == 'populer' ? Icons.local_fire_department : Icons.access_time,
                  size: 14,
                  color: widget.type == 'populer' ? _kOrange : Colors.blue,
                ),
                const SizedBox(width: 4),
                Text(
                  widget.type == 'populer' ? 'Populer' : 'Terbaru',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: widget.type == 'populer' ? _kOrange : Colors.blue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearch,
        style: GoogleFonts.poppins(fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Cari resep...',
          hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 14),
          prefixIcon: const Icon(Icons.search, color: _kOrange, size: 22),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close, size: 18, color: Colors.grey),
                  onPressed: () {
                    _searchController.clear();
                    _onSearch('');
                  },
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey[200]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey[200]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _kOrange, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _buildResultCount() {
    final count = _filteredResep.length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.restaurant_menu, size: 16, color: _kOrange),
          const SizedBox(width: 6),
          Text(
            '$count Resep ditemukan',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: _kOrange),
      );
    }

    if (_error.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 60, color: Colors.grey),
            const SizedBox(height: 16),
            Text('Gagal memuat resep', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(_error, style: GoogleFonts.poppins(color: Colors.grey, fontSize: 13), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh),
              label: Text('Coba Lagi', style: GoogleFonts.poppins()),
              style: ElevatedButton.styleFrom(backgroundColor: _kOrange, foregroundColor: Colors.white),
            ),
          ],
        ),
      );
    }

    if (_filteredResep.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🍽️', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isEmpty ? 'Belum ada resep.' : 'Resep tidak ditemukan',
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 8),
            Text(
              _searchQuery.isEmpty ? 'Belum ada resep untuk saat ini.' : 'Coba gunakan kata kunci lain.',
              style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.62,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
      ),
      itemCount: _filteredResep.length,
      itemBuilder: (context, index) {
        return _ResepGridCard(resep: _filteredResep[index]);
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Card Widget for Grid
// ─────────────────────────────────────────────────────────────────────────────
class _ResepGridCard extends StatefulWidget {
  final ResepModel resep;
  const _ResepGridCard({required this.resep});

  @override
  State<_ResepGridCard> createState() => _ResepGridCardState();
}

class _ResepGridCardState extends State<_ResepGridCard> {
  static const _kOrange = Color(0xFFFF6B35);

  Future<void> _toggleFav() async {
    try {
      final favProvider = Provider.of<FavoritProvider>(context, listen: false);
      final success = await favProvider.toggleFavorit(widget.resep);
      if (!success) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengubah favorit')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengubah favorit')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFav = context.watch<FavoritProvider>().isFavorite(widget.resep.id);

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppRoutes.detail, arguments: widget.resep.id),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(18),
                    topRight: Radius.circular(18),
                  ),
                  child: SizedBox(
                    height: 130,
                    width: double.infinity,
                    child: Hero(
                      tag: 'resep_image_${widget.resep.id}',
                      child: CachedNetworkImage(
                        imageUrl: widget.resep.fotoUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: const Color(0xFFF5F5F5),
                          child: const Center(child: CircularProgressIndicator(strokeWidth: 2, color: _kOrange)),
                        ),
                        errorWidget: (context, url, error) {
                          return Container(
                            color: const Color(0xFFFFE0CC),
                            child: const Icon(Icons.fastfood, size: 40, color: _kOrange),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: _toggleFav,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (Widget child, Animation<double> animation) {
                          return ScaleTransition(scale: animation, child: child);
                        },
                        child: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          key: ValueKey<bool>(isFav),
                          color: isFav ? Colors.red : Colors.grey[400],
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.resep.namaResep,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.resep.asalDaerah,
                      style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[600]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        const Icon(Icons.timer_outlined, size: 12, color: _kOrange),
                        const SizedBox(width: 3),
                        Text(
                          '${widget.resep.durasi} m',
                          style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[700]),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.restaurant, size: 12, color: _kOrange),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            '${widget.resep.porsi} porsi',
                            style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[700]),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
