import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/resep_provider.dart';
import '../providers/favorit_provider.dart';
import '../providers/auth_provider.dart';
import '../models/resep_model.dart';
import '../models/kategori_model.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'list_resep_screen.dart';
import 'home_screen.dart';
import '../providers/language_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Konstanta warna tema
// ─────────────────────────────────────────────────────────────────────────────
const _kOrange = Color(0xFFFF6B35);
const _kOrangeLight = Color(0xFFFFF3EC);
const _kCream = Color(0xFFFFF8F0);
const _kOrangeDark = Color(0xFFE55A20);

// ─────────────────────────────────────────────────────────────────────────────
// BerandaView
// ─────────────────────────────────────────────────────────────────────────────
class BerandaView extends StatefulWidget {
  const BerandaView({super.key});

  @override
  State<BerandaView> createState() => _BerandaViewState();
}

class _BerandaViewState extends State<BerandaView> {
  int? _selectedKategoriId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<ResepProvider>(context, listen: false);
      provider.getKategori();
      provider.getResepPopuler();
      provider.getResepTerbaru();
      
      // Load favorites so ResepCard knows the current state
      Provider.of<FavoritProvider>(context, listen: false).getFavorit();
    });
  }

  void _onCategorySelected(int? kategoriId) {
    setState(() => _selectedKategoriId = kategoriId);
    final provider = Provider.of<ResepProvider>(context, listen: false);
    provider.getResepPopuler(kategoriId: kategoriId);
    provider.getResepTerbaru(kategoriId: kategoriId);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final userName = auth.user?.name ?? 'Sobat';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFFF57C00),
          onRefresh: () async {
            final provider = Provider.of<ResepProvider>(context, listen: false);
            await provider.getKategori();
            await provider.getResepPopuler(kategoriId: _selectedKategoriId);
            await provider.getResepTerbaru(kategoriId: _selectedKategoriId);
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            slivers: [
              // ── Hero Banner ──────────────────────────────────────────────
              SliverToBoxAdapter(child: _HeroBanner(userName: userName)),

              // ── Kategori ─────────────────────────────────────────────────
              SliverToBoxAdapter(child: _buildSectionHeader(context, context.watch<LanguageProvider>().translate('Kategori'), onTap: _goToMenu)),
              SliverToBoxAdapter(
                child: _KategoriSection(
                  selectedKategoriId: _selectedKategoriId,
                  onCategorySelected: _onCategorySelected,
                ),
              ),

              // ── Resep Populer ─────────────────────────────────────────────
              SliverToBoxAdapter(child: _buildSectionHeader(context, context.watch<LanguageProvider>().translate('Resep Populer'), onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const ListResepScreen(title: 'Resep Populer', type: 'populer')));
              })),
              SliverToBoxAdapter(child: const _ResepPopulerSection()),

              // ── Resep Terbaru ─────────────────────────────────────────────
              SliverToBoxAdapter(child: _buildSectionHeader(context, context.watch<LanguageProvider>().translate('Resep Terbaru'), onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const ListResepScreen(title: 'Resep Terbaru', type: 'terbaru')));
              })),
              SliverToBoxAdapter(child: const _ResepTerbaruSection()),

              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          GestureDetector(
            onTap: onTap,
            child: Row(
              children: [
                Text(
                  context.watch<LanguageProvider>().translate('Lihat semua'),
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _kOrange,
                  ),
                ),
                const Icon(Icons.chevron_right, size: 18, color: _kOrange),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _goToMenu() {
    // Navigate to tab index 1 (Cari/Menu)
    final homeState = context.findAncestorStateOfType<HomeScreenState>();
    homeState?.switchToTab(1);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero Banner Widget
// ─────────────────────────────────────────────────────────────────────────────
class _HeroBanner extends StatelessWidget {
  final String userName;
  const _HeroBanner({required this.userName});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      margin: const EdgeInsets.all(0),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFFEDD8), Color(0xFFFFC89A), Color(0xFFFFAA6B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            top: -30,
            right: -20,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: _kOrange.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -40,
            right: 80,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: _kOrange.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Hero food image on the right
          Positioned(
            right: -10,
            top: 10,
            bottom: 10,
            child: Container(
              width: 160,
              decoration: const BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(80),
                  bottomLeft: Radius.circular(80),
                ),
              ),
              child: const Center(
                child: Icon(Icons.restaurant_menu, size: 80, color: Colors.white70),
              ),
            ),
          ),
          // Text content
          Positioned(
            left: 20,
            top: 30,
            right: 170,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selamat pagi,',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        userName,
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text('❤️', style: TextStyle(fontSize: 18)),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Yuk, temukan resep masakan tradisional favoritmu hari ini! 😊',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.black54,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          // Notification button
          Positioned(
            top: 12,
            right: 16,
            child: _NotifButton(),
          ),
        ],
      ),
    );
  }
}

extension _PipeExtension<T extends Widget> on T {
  Widget pipe(Widget Function(T child) builder) => builder(this);
}

// ─────────────────────────────────────────────────────────────────────────────
// Notification Button
// ─────────────────────────────────────────────────────────────────────────────
class _NotifButton extends StatefulWidget {
  @override
  State<_NotifButton> createState() => _NotifButtonState();
}

class _NotifButtonState extends State<_NotifButton> {
  bool _hasNotif = true;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() => _hasNotif = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Tidak ada notifikasi baru',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: _kOrange,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            duration: const Duration(seconds: 2),
          ),
        );
      },
      child: Stack(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(Icons.notifications_outlined, color: Colors.black87, size: 22),
          ),
          if (_hasNotif)
            Positioned(
              top: 6,
              right: 6,
              child: Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: _kOrange,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// Search Bar Removed
// ─────────────────────────────────────────────────────────────────────────────
// Kategori Section
// ─────────────────────────────────────────────────────────────────────────────
class _KategoriSection extends StatelessWidget {
  final int? selectedKategoriId;
  final Function(int?) onCategorySelected;

  const _KategoriSection({
    required this.selectedKategoriId,
    required this.onCategorySelected,
  });

  IconData _getKategoriIconData(String name) {
    final n = name.toLowerCase();
    if (n.contains('semua')) return Icons.grid_view_rounded;
    if (n.contains('daerah') || n.contains('nusantara')) return Icons.ramen_dining_rounded;
    if (n.contains('sup') || n.contains('kuah') || n.contains('soto')) return Icons.soup_kitchen_rounded;
    if (n.contains('sate')) return Icons.kebab_dining_rounded;
    if (n.contains('kue') || n.contains('jajanan') || n.contains('tradisional')) return Icons.cake_rounded;
    if (n.contains('minuman') || n.contains('jus') || n.contains('teh')) return Icons.local_drink_rounded;
    if (n.contains('ayam')) return Icons.set_meal_rounded;
    if (n.contains('ikan') || n.contains('seafood')) return Icons.phishing_rounded;
    if (n.contains('sayur')) return Icons.grass_rounded;
    if (n.contains('nasi') || n.contains('beras')) return Icons.rice_bowl_rounded;
    return Icons.restaurant_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ResepProvider>(
      builder: (context, provider, _) {
        if (provider.isLoadingKategori) {
          return const SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator(color: _kOrange, strokeWidth: 2)),
          );
        }

        final List<KategoriModel?> items = [null, ...provider.kategoriList];

        return SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final kategori = items[index];
              final label = kategori?.namaKategori ?? 'Semua';
              final iconData = _getKategoriIconData(label);
              final isSelected = kategori?.id == selectedKategoriId;

              return GestureDetector(
                onTap: () {
                  onCategorySelected(kategori?.id);
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 12, top: 12, bottom: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: isSelected ? _kOrange : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: isSelected 
                                ? _kOrange.withValues(alpha: 0.3) 
                                : Colors.black.withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Icon(
                            iconData,
                            color: isSelected ? Colors.white : _kOrange,
                            size: 28,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: 70,
                        child: Text(
                          label,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                            color: isSelected ? _kOrange : Colors.black87,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Resep Populer Section
// ─────────────────────────────────────────────────────────────────────────────
class _ResepPopulerSection extends StatelessWidget {
  const _ResepPopulerSection();

  @override
  Widget build(BuildContext context) {
    return Consumer<ResepProvider>(
      builder: (context, provider, _) {
        if (provider.isLoadingPopuler) {
          return const SizedBox(
            height: 240,
            child: Center(child: CircularProgressIndicator(color: _kOrange, strokeWidth: 2)),
          );
        }

        List<ResepModel> list = provider.resepPopuler;

        if (list.isEmpty) {
          return SizedBox(
            height: 240,
            child: Center(
              child: Text('Belum ada resep populer.', style: GoogleFonts.poppins(color: Colors.grey[600])),
            ),
          );
        }

        return SizedBox(
          height: 240,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final resep = list[index];
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: _ResepCardHome(
                  resep: resep,
                  heroTag: 'populer_${resep.id}',
                ),
              );
            },
          ),
        );
      },
    );
  }
} // <-- ADDED MISSING BRACE

// ─────────────────────────────────────────────────────────────────────────────
// Resep Terbaru Section
// ─────────────────────────────────────────────────────────────────────────────
class _ResepTerbaruSection extends StatelessWidget {
  const _ResepTerbaruSection();

  @override
  Widget build(BuildContext context) {
    return Consumer<ResepProvider>(
      builder: (context, provider, _) {
        if (provider.isLoadingTerbaru) {
          return const SizedBox(
            height: 240,
            child: Center(child: CircularProgressIndicator(color: _kOrange, strokeWidth: 2)),
          );
        }

        List<ResepModel> list = provider.resepTerbaru;

        if (list.isEmpty) {
          return SizedBox(
            height: 240,
            child: Center(
              child: Text('Belum ada resep terbaru.', style: GoogleFonts.poppins(color: Colors.grey[600])),
            ),
          );
        }

        return SizedBox(
          height: 240,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final resep = list[index];
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: _ResepCardHome(
                  resep: resep,
                  heroTag: 'terbaru_${resep.id}',
                  showBadge: true,
                ),
              );
            },
          ),
        );
      },
    );
  }
} // <-- ADDED MISSING BRACE

// ─────────────────────────────────────────────────────────────────────────────
// Resep Card Home (dengan data dari API)
// ─────────────────────────────────────────────────────────────────────────────
class _ResepCardHome extends StatefulWidget {
  final ResepModel resep;
  final String heroTag;
  final bool showBadge;

  const _ResepCardHome({
    required this.resep,
    required this.heroTag,
    this.showBadge = false,
  });

  @override
  State<_ResepCardHome> createState() => _ResepCardHomeState();
}

class _ResepCardHomeState extends State<_ResepCardHome> {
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
    return Hero(
      tag: widget.heroTag,
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: 170,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: InkWell(
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.detail,
              arguments: widget.resep.id,
            ),
            borderRadius: BorderRadius.circular(20),
            child: _buildCardContent(),
          ),
        ),
      ),
    );
  }

  Widget _buildCardContent() {
    final isFav = context.watch<FavoritProvider>().isFavorite(widget.resep.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Image area
        Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                child: _buildImage(),
              ),
              // Rating badge removed

              // Baru badge top-left (if terbaru)
              if (widget.showBadge)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _kOrange,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Baru',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          // Info area
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          widget.resep.namaResep,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      GestureDetector(
                        onTap: _toggleFav,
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
                    ],
                  ),
                  Text(
                    widget.resep.asalDaerah,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: Colors.grey[500],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    children: [
                      const Icon(Icons.timer_outlined, size: 13, color: _kOrange),
                      const SizedBox(width: 3),
                      Text(
                        '${widget.resep.durasi} mnt',
                        style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[600]),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.restaurant_outlined, size: 13, color: _kOrange),
                      const SizedBox(width: 3),
                      Text(
                        '${widget.resep.porsi} porsi',
                        style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      );
  }

  Widget _buildImage() {
    if (widget.resep.fotoUrl.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: widget.resep.fotoUrl,
        width: 170,
        height: 130,
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(
          width: 170, height: 130,
          color: Colors.orange[50],
          child: const Center(child: CircularProgressIndicator(color: _kOrange, strokeWidth: 2)),
        ),
        errorWidget: (_, __, ___) => _fallbackIcon(),
      );
    }
    return _fallbackIcon();
  }

  Widget _fallbackIcon() {
    return Container(
      width: 170,
      height: 130,
      color: Colors.grey[200],
      child: const Center(
        child: Icon(Icons.fastfood, size: 40, color: Colors.grey),
      ),
    );
  }

}
