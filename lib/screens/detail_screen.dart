import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher_string.dart';
import '../models/content_item.dart';
import '../services/api_service.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Future<ContentItem> _detailFuture;
  late String menu;
  late String id;
  late String title;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    menu = args['menu'] as String;
    id = args['id'] as String;
    title = args['title'] as String;
    _detailFuture = ApiService.fetchDetail(menu, id);
  }

  Future<void> _openUrl(String url) async {
    if (url.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('URL tidak tersedia')));
      return;
    }

    if (await canLaunchUrlString(url)) {
      await launchUrlString(url);
      return;
    }

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Tidak dapat membuka URL.')));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ContentItem>(
      future: _detailFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: Text(title)),
            body: Center(child: Text('Error: ${snapshot.error}')),
          );
        }

        final item = snapshot.requireData;
        return Scaffold(
          appBar: AppBar(title: Text(title)),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImage(item.imageUrl),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          if (item.source.isNotEmpty)
                            Text(
                              item.source,
                              style: const TextStyle(color: Colors.black54),
                            ),
                          if (item.source.isNotEmpty) const SizedBox(width: 12),
                          Text(
                            item.publishedAt.isEmpty
                                ? '-'
                                : item.publishedAt.split('T').first,
                            style: const TextStyle(color: Colors.black54),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        item.summary,
                        style: const TextStyle(fontSize: 16, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openUrl(item.url),
            icon: const Icon(Icons.open_in_browser),
            label: const Text('Buka Web'),
          ),
        );
      },
    );
  }

  Widget _buildImage(String imageUrl) {
    if (imageUrl.isEmpty) {
      return Container(
        width: double.infinity,
        height: 240,
        color: Colors.grey.shade200,
        alignment: Alignment.center,
        child: const Icon(
          Icons.image_not_supported,
          size: 64,
          color: Colors.grey,
        ),
      );
    }

    return Image.network(
      imageUrl,
      width: double.infinity,
      height: 240,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: 240,
          color: Colors.grey.shade200,
          alignment: Alignment.center,
          child: const Icon(Icons.broken_image, size: 64, color: Colors.grey),
        );
      },
    );
  }
}
