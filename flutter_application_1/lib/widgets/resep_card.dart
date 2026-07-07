import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/resep_model.dart';
import '../routes/app_routes.dart';
import 'package:provider/provider.dart';
import '../providers/favorit_provider.dart';

class ResepCard extends StatefulWidget {
  final ResepModel resep;
  final bool isGrid;

  const ResepCard({
    super.key,
    required this.resep,
    this.isGrid = false,
  });

  @override
  State<ResepCard> createState() => _ResepCardState();
}

class _ResepCardState extends State<ResepCard> {
  Future<void> _toggleFavorite() async {
    try {
      final favProvider = Provider.of<FavoritProvider>(context, listen: false);
      final success = await favProvider.toggleFavorit(widget.resep);
      if (!success) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengubah favorit')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal mengubah favorit')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.watch<FavoritProvider>().isFavorite(widget.resep.id);

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, AppRoutes.detail, arguments: widget.resep.id);
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        clipBehavior: Clip.antiAlias,
        elevation: 2,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: Colors.white,
        child: Stack(
          children: [
            widget.isGrid ? _buildGridContent() : _buildListContent(),
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: _toggleFavorite,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.white70,
                    shape: BoxShape.circle,
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (Widget child, Animation<double> animation) {
                      return ScaleTransition(scale: animation, child: child);
                    },
                    child: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      key: ValueKey<bool>(isFavorite),
                      color: isFavorite ? Colors.red : Colors.grey[400],
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListContent() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          height: 120,
          child: _buildImage(),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: _buildDetails(),
          ),
        ),
      ],
    );
  }

  Widget _buildGridContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SizedBox(
            width: double.infinity,
            child: _buildImage(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: _buildDetails(),
        ),
      ],
    );
  }

  Widget _buildImage() {
    String imageUrl = widget.resep.fotoUrl;

    return Hero(
      tag: 'resep_image_${widget.resep.id}',
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        placeholder: (context, url) => const Center(
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        errorWidget: (context, url, error) => Container(
          color: Colors.grey[200],
          child: const Icon(Icons.fastfood, color: Colors.grey, size: 40),
        ),
      ),
    );
  }

  Widget _buildDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.resep.namaResep,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              widget.resep.asalDaerah,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.timer_outlined, size: 14, color: Colors.orange),
            const SizedBox(width: 4),
            Text('${widget.resep.durasi} m', style: TextStyle(fontSize: 11, color: Colors.grey[700])),
            
            const SizedBox(width: 10),
            const Icon(Icons.restaurant, size: 14, color: Colors.orange),
            const SizedBox(width: 4),
            Text('${widget.resep.porsi} porsi', style: TextStyle(fontSize: 11, color: Colors.grey[700])),
            
            const Spacer(),
          ],
        ),
      ],
    );
  }
}
