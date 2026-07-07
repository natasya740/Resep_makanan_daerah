import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/resep_model.dart';
import 'admin_tambah_resep_view.dart';
class AdminValidasiView extends StatefulWidget {
  const AdminValidasiView({super.key});

  @override
  State<AdminValidasiView> createState() => _AdminValidasiViewState();
}

class _AdminValidasiViewState extends State<AdminValidasiView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().fetchPendingResep();
      context.read<AdminProvider>().fetchAllResep(); // For the other tab
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text(
            'Validasi Resep',
            style: GoogleFonts.poppins(
              color: const Color(0xFF2D2D2D),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          bottom: TabBar(
            labelColor: const Color(0xFFF57C00),
            unselectedLabelColor: Colors.grey,
            indicatorColor: const Color(0xFFF57C00),
            labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            tabs: const [
              Tab(text: 'Menunggu'),
              Tab(text: 'Semua Resep'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _PendingTab(),
            _SemuaResepTab(),
          ],
        ),
      ),
    );
  }
}

class _PendingTab extends StatelessWidget {
  const _PendingTab();

  void _handleStatus(BuildContext context, int id, String status) async {
    final success = await context.read<AdminProvider>().updateResepStatus(id, status);
    if (context.mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status resep berhasil diubah menjadi $status', style: GoogleFonts.poppins(color: Colors.white)),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengubah status', style: GoogleFonts.poppins(color: Colors.white)),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final pending = admin.pendingResep;

    if (admin.isLoading && pending.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (pending.isEmpty) {
      return Center(
        child: Text(
          'Tidak ada resep yang menunggu validasi',
          style: GoogleFonts.poppins(color: Colors.grey),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => admin.fetchPendingResep(),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: pending.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final resep = pending[index];
          return Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                final model = ResepModel.fromJson(resep);
                Navigator.pushNamed(context, '/detail', arguments: model.id);
              },
              child: Padding(
                padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey[200],
                      child: resep['foto_url'] != null
                          ? CachedNetworkImage(
                              imageUrl: resep['foto_url'],
                              fit: BoxFit.cover,
                            )
                          : const Icon(Icons.fastfood, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          resep['nama_resep'] ?? '',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          'Oleh: ${resep['user']?['nama'] ?? 'Unknown'}',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => _handleStatus(context, resep['id'], 'approved'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  padding: EdgeInsets.zero,
                                ),
                                child: Text('Setujui', style: GoogleFonts.poppins(color: Colors.white, fontSize: 12)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _handleStatus(context, resep['id'], 'rejected'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.red,
                                  side: const BorderSide(color: Colors.red),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  padding: EdgeInsets.zero,
                                ),
                                child: Text('Tolak', style: GoogleFonts.poppins(fontSize: 12)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ),
          );
        },
      ),
    );
  }
}

class _SemuaResepTab extends StatelessWidget {
  const _SemuaResepTab();

  void _handleSection(BuildContext context, int id, String currentSection) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Ubah Section Resep',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                title: Text('Biasa', style: GoogleFonts.poppins()),
                trailing: currentSection == 'biasa' ? const Icon(Icons.check, color: Colors.orange) : null,
                onTap: () async {
                  Navigator.pop(ctx);
                  await context.read<AdminProvider>().updateResepSection(id, 'biasa');
                },
              ),
              ListTile(
                title: Text('Populer', style: GoogleFonts.poppins()),
                trailing: currentSection == 'populer' ? const Icon(Icons.check, color: Colors.orange) : null,
                onTap: () async {
                  Navigator.pop(ctx);
                  await context.read<AdminProvider>().updateResepSection(id, 'populer');
                },
              ),
              ListTile(
                title: Text('Terbaru', style: GoogleFonts.poppins()),
                trailing: currentSection == 'terbaru' ? const Icon(Icons.check, color: Colors.orange) : null,
                onTap: () async {
                  Navigator.pop(ctx);
                  await context.read<AdminProvider>().updateResepSection(id, 'terbaru');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleDelete(BuildContext context, int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus Resep', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text('Apakah Anda yakin ingin menghapus resep ini? Tindakan ini tidak dapat dibatalkan.', style: GoogleFonts.poppins()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: GoogleFonts.poppins(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await context.read<AdminProvider>().deleteResep(id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success ? 'Resep berhasil dihapus' : 'Gagal menghapus resep', style: GoogleFonts.poppins(color: Colors.white)),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Hapus', style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final resepList = admin.allResep;

    if (admin.isLoading && resepList.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (resepList.isEmpty) {
      return Center(
        child: Text(
          'Belum ada resep yang disetujui',
          style: GoogleFonts.poppins(color: Colors.grey),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => admin.fetchAllResep(),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: resepList.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final resep = resepList[index];
          final section = resep['section'] ?? 'biasa';
          return Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              onTap: () {
                final model = ResepModel.fromJson(resep);
                Navigator.pushNamed(context, '/detail', arguments: model.id);
              },
              contentPadding: const EdgeInsets.all(12),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 60,
                  height: 60,
                  color: Colors.grey[200],
                  child: resep['foto_url'] != null
                      ? CachedNetworkImage(
                          imageUrl: resep['foto_url'],
                          fit: BoxFit.cover,
                        )
                      : const Icon(Icons.fastfood, color: Colors.grey),
                ),
              ),
              title: Text(
                resep['nama_resep'] ?? '',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Oleh: ${resep['user']?['nama'] ?? 'Unknown'}',
                    style: GoogleFonts.poppins(fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: section == 'populer' ? Colors.red.withOpacity(0.1) : section == 'terbaru' ? Colors.blue.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      section.toString().toUpperCase(),
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: section == 'populer' ? Colors.red : section == 'terbaru' ? Colors.blue : Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),
              trailing: PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.grey),
                onSelected: (value) {
                  if (value == 'section') {
                    _handleSection(context, resep['id'], section);
                  } else if (value == 'edit') {
                    final model = ResepModel.fromJson(resep);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AdminTambahResepView(resep: model),
                      ),
                    );
                  } else if (value == 'delete') {
                    _handleDelete(context, resep['id']);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'section',
                    child: Row(
                      children: [
                        const Icon(Icons.label, size: 20, color: Colors.blue),
                        const SizedBox(width: 8),
                        Text('Ubah Section', style: GoogleFonts.poppins()),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        const Icon(Icons.edit, size: 20, color: Colors.orange),
                        const SizedBox(width: 8),
                        Text('Edit Resep', style: GoogleFonts.poppins()),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        const Icon(Icons.delete, size: 20, color: Colors.red),
                        const SizedBox(width: 8),
                        Text('Hapus Resep', style: GoogleFonts.poppins()),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
