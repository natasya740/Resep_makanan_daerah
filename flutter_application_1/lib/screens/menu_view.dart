import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/resep_model.dart';
import '../models/kategori_model.dart';
import '../services/api_service.dart';
import '../widgets/resep_card.dart';
import 'list_resep_screen.dart';

class MenuView extends StatefulWidget {
  const MenuView({super.key});

  @override
  State<MenuView> createState() => _MenuViewState();
}

class _MenuViewState extends State<MenuView> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  
  bool _isSearchingOrFiltering = false;
  bool _isLoading = false;
  
  List<ResepModel> _searchResults = [];
  
  List<dynamic> _daerahList = [];
  List<KategoriModel> _kategoriList = [];
  List<ResepModel> _resepPopulerList = [];
  
  bool _isLoadingInitial = true;

  // Filter States
  String? _selectedDaerah;
  String? _selectedKategori;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoadingInitial = true);
    try {
      final resDaerah = await ApiService.get('/daerah');
      final resKategori = await ApiService.get('/kategori');
      final resPopuler = await ApiService.get('/resep'); // Fetch all recipes, not just populer
      
      if (resDaerah.statusCode == 200) {
        _daerahList = json.decode(resDaerah.body)['data'];
      }
      if (resKategori.statusCode == 200) {
        Iterable l = json.decode(resKategori.body)['data'];
        _kategoriList = List<KategoriModel>.from(l.map((model) => KategoriModel.fromJson(model)));
      }
      if (resPopuler.statusCode == 200) {
        Iterable l = json.decode(resPopuler.body)['data'];
        _resepPopulerList = List<ResepModel>.from(l.map((model) => ResepModel.fromJson(model)));
        _searchResults = List<ResepModel>.from(_resepPopulerList); // Ensure search results are populated initially
      }
    } catch (e) {
      debugPrint('Error loading initial data: $e');
    }
    if (mounted) setState(() => _isLoadingInitial = false);
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _applySearchAndFilter();
    });
  }

  Future<void> _applySearchAndFilter() async {
    final query = _searchController.text.trim();
    if (query.isEmpty && _selectedDaerah == null && _selectedKategori == null) {
      if (mounted) setState(() => _isSearchingOrFiltering = false);
      return;
    }

    if (mounted) {
      setState(() {
        _isSearchingOrFiltering = true;
        _isLoading = true;
      });
    }

    try {
      List<String> queryParams = [];
      if (query.isNotEmpty) queryParams.add('keyword=$query');
      if (_selectedDaerah != null) queryParams.add('asal_daerah=$_selectedDaerah');
      if (_selectedKategori != null) queryParams.add('kategori=$_selectedKategori');
      
      final paramString = queryParams.isEmpty ? '' : '?${queryParams.join('&')}';
      
      final response = await ApiService.get('/resep/filter$paramString');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        Iterable l = data['data'];
        final results = List<ResepModel>.from(l.map((model) => ResepModel.fromJson(model)));
        if (mounted) {
          setState(() {
            _searchResults = results;
          });
        }
      }
    } catch (e) {
      debugPrint('Error filtering: $e');
    }
    
    if (mounted) setState(() => _isLoading = false);
  }

  void _resetFilter() {
    setState(() {
      _selectedDaerah = null;
      _selectedKategori = null;
      _searchController.clear();
      _isSearchingOrFiltering = false;
    });
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text('Filter Pencarian', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 24),
                    
                    // Filter Daerah
                    Text('Asal Daerah', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          hint: Text('Pilih Daerah', style: GoogleFonts.poppins(color: Colors.grey)),
                          value: _selectedDaerah,
                          items: _daerahList.map((d) {
                            return DropdownMenuItem<String>(
                              value: d['asal_daerah'],
                              child: Text(d['asal_daerah'], style: GoogleFonts.poppins()),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setModalState(() => _selectedDaerah = val);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Filter Kategori
                    Text('Kategori', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          hint: Text('Pilih Kategori', style: GoogleFonts.poppins(color: Colors.grey)),
                          value: _selectedKategori,
                          items: _kategoriList.map((cat) {
                            return DropdownMenuItem<String>(
                              value: cat.id.toString(), // Send ID to backend
                              child: Text(cat.namaKategori, style: GoogleFonts.poppins()),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setModalState(() => _selectedKategori = val);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setModalState(() {
                                _selectedDaerah = null;
                                _selectedKategori = null;
                              });
                              _resetFilter();
                              Navigator.pop(context);
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              side: const BorderSide(color: Color(0xFFF57C00)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text('Reset', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: const Color(0xFFF57C00))),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _applySearchAndFilter();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF57C00),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text('Terapkan', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor ?? Colors.transparent,
        elevation: 0,
        title: Text('Cari Resep', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: _isLoadingInitial
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFF57C00)))
          : RefreshIndicator(
              onRefresh: _loadInitialData,
              color: const Color(0xFFF57C00),
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: TextField(
                                controller: _searchController,
                                onChanged: _onSearchChanged,
                                decoration: InputDecoration(
                                  hintText: 'Cari resep, bahan, daerah...',
                                  hintStyle: GoogleFonts.poppins(color: Colors.grey),
                                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                                  filled: true,
                                  fillColor: Theme.of(context).cardColor,
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          GestureDetector(
                            onTap: _showFilterBottomSheet,
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF57C00),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: const [
                                  BoxShadow(color: Color(0x33F57C00), blurRadius: 8, offset: Offset(0, 4)),
                                ],
                              ),
                              child: const Icon(Icons.tune, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_isSearchingOrFiltering)
                    _buildSearchResults()
                  else
                    _buildJelajahiSection(),
                ],
              ),
            ),
    );
  }

  Widget _buildSearchResults() {
    if (_isLoading) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.only(top: 50),
          child: Center(child: CircularProgressIndicator(color: Color(0xFFF57C00))),
        ),
      );
    }
    
    if (_searchResults.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: 50),
          child: Center(
            child: Column(
              children: [
                Icon(Icons.search_off, size: 64, color: Colors.grey[300]),
                const SizedBox(height: 16),
                Text('Tidak ada resep yang ditemukan', style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 16)),
              ],
            ),
          ),
        ),
      );
    }
    
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ResepCard(
                resep: _searchResults[index],
                isGrid: false,
              ),
            );
          },
          childCount: _searchResults.length,
        ),
      ),
    );
  }

  Widget _buildJelajahiSection() {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Text('Jelajahi Resep', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
          ),
          const SizedBox(height: 16),
          
          if (_daerahList.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Text('Pilih Daerah', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black54)),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: _daerahList.length,
                itemBuilder: (context, index) {
                  final d = _daerahList[index];
                  return GestureDetector(
                    onTap: () {
                      _selectedDaerah = d['asal_daerah'];
                      _applySearchAndFilter();
                    },
                    child: Container(
                      width: 110,
                      margin: const EdgeInsets.only(right: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 70,
                            decoration: BoxDecoration(
                              color: Colors.blue[50],
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Center(
                              child: Icon(Icons.location_on, color: Colors.blue, size: 32),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(d['asal_daerah'], style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                          Text('${d['count']} resep', style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
          ],

          if (_kategoriList.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Text('Kategori Masakan', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black54)),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: _kategoriList.length,
                itemBuilder: (context, index) {
                  final cat = _kategoriList[index];
                  return GestureDetector(
                    onTap: () {
                      _selectedKategori = cat.id.toString();
                      _applySearchAndFilter();
                    },
                    child: Container(
                      width: 110,
                      margin: const EdgeInsets.only(right: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 70,
                            decoration: BoxDecoration(
                              color: Colors.orange[50],
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Center(
                              child: Icon(Icons.restaurant_menu, color: Color(0xFFF57C00), size: 32),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(cat.namaKategori, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                          Text('${cat.resepCount ?? 0} resep', style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
          ],
          
          if (_resepPopulerList.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Resep Populer', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const ListResepScreen(title: 'Resep Populer', type: 'populer')));
                    },
                    child: Text('Lihat Semua', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFFF57C00))),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: _resepPopulerList.length > 5 ? 5 : _resepPopulerList.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: ResepCard(
                    resep: _resepPopulerList[index],
                    isGrid: false,
                  ),
                );
              },
            ),
            const SizedBox(height: 32),
          ],
        ],
      ),
    );
  }
}
