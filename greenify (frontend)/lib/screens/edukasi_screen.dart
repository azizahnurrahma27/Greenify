import 'package:flutter/material.dart';
import 'dart:typed_data';
import '../services/edukasi_service.dart';
import '../utils/secure_storage.dart';
import 'edit_tambah_edukasi.dart';
import '../providers/auth_provider.dart';
import 'package:provider/provider.dart';
import 'detail_edukasi_screen.dart';

class EdukasiScreen extends StatefulWidget {
  const EdukasiScreen({Key? key}) : super(key: key);

  @override
  _EdukasiScreenState createState() => _EdukasiScreenState();
}

class _EdukasiScreenState extends State<EdukasiScreen> {
  List<dynamic> _edukasi = [];
  bool _isLoading = true;
  String? _searchQuery;

  @override
  void initState() {
    super.initState();
    _loadEdukasi();
  }

  Future<void> _loadEdukasi() async {
    setState(() => _isLoading = true);
    try {
      final result = _searchQuery != null && _searchQuery!.isNotEmpty
          ? await EdukasiService.searchEdukasi(_searchQuery!)
          : await EdukasiService.getAllEdukasi();

      print('API result: $result'); // DEBUG: print API result

      if (result['success'] == true && result['data'] is List) {
        setState(() => _edukasi = result['data']);
        
        // Debug: Print image URLs
        for (var item in _edukasi) {
          print('Edukasi ID: ${item['id']}');
          print('Foto URL: ${item['foto_url']}');
          print('---');
        }
      } else {
        setState(() => _edukasi = []);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Gagal memuat edukasi: ${result['message'] ?? 'Data tidak ditemukan'}',
              ),
            ),
          );
        }
      }
    } catch (e) {
      print('Error loading edukasi: $e');
      setState(() => _edukasi = []);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _deleteEdukasi(int id) async {
    // Show confirmation dialog
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi'),
        content: const Text('Apakah Anda yakin ingin menghapus edukasi ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final result = await EdukasiService.deleteEdukasi(id);
      if (result['success']) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Edukasi berhasil dihapus')),
          );
          _loadEdukasi();
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal menghapus edukasi: ${result['message']}'),
            ),
          );
        }
      }
    } catch (e) {
      print('Error deleting edukasi: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus edukasi: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    bool isOwner(Map<String, dynamic> edukasi) {
      // Check both user_id and dosen.user_id for ownership
      if (edukasi['user'] != null) {
        return edukasi['user']['id'].toString() == authProvider.userId;
      }
      if (edukasi['dosen'] != null && edukasi['dosen']['user'] != null) {
        return edukasi['dosen']['user']['id'].toString() == authProvider.userId;
      }
      return false;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edukasi Gizi'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () async {
              final query = await showDialog<String>(
                context: context,
                builder: (context) => _SearchDialog(initialQuery: _searchQuery),
              );
              if (query != null) {
                setState(() => _searchQuery = query);
                _loadEdukasi();
              }
            },
          ),
          if (_searchQuery != null && _searchQuery!.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                setState(() => _searchQuery = null);
                _loadEdukasi();
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _edukasi.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadEdukasi,
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.6,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: _edukasi.length,
                    itemBuilder: (context, index) {
                      final edukasi = _edukasi[index];
                      return _buildEdukasiCard(
                        context,
                        edukasi,
                        isOwner(edukasi),
                        authProvider,
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const EditTambahEdukasiScreen(),
            ),
          );
          if (result == true) {
            _loadEdukasi();
          }
        },
        backgroundColor: Colors.green,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.school,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery != null && _searchQuery!.isNotEmpty
                ? 'Tidak ada hasil untuk "$_searchQuery"'
                : 'Belum ada edukasi',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery != null && _searchQuery!.isNotEmpty
                ? 'Coba kata kunci lain'
                : 'Tambahkan edukasi pertama Anda',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEdukasiCard(
  BuildContext context,
  Map<String, dynamic> edukasi,
  bool isOwner,
  AuthProvider authProvider,
) {
  return GestureDetector(
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailEdukasiScreen(edukasi: edukasi),
      ),
    ),
    child: Card(
      elevation: 9,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image section - Fixed height instead of AspectRatio
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(12),
            ),
            child: SizedBox(
              height: 130, // Fixed height instead of AspectRatio
              width: double.infinity,
              child: _buildImageWidget(edukasi),
            ),
          ),
          // Content section - Better space management
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8), // Reduced padding
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    edukasi['judul'] ?? 'Judul tidak tersedia',
                    style: const TextStyle(
                      fontSize: 14, // Slightly smaller
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Description
                  Text(
                    edukasi['isi'] ?? 'Deskripsi tidak tersedia',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  // Author info - More compact
                  if (edukasi['dosen'] != null)
                    Text(
                      'Oleh: ${edukasi['dosen']['nama'] ?? 'Unknown'}',
                      style: const TextStyle(
                        fontSize: 9,
                        color: Colors.blue,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const Spacer(),
                  // Action buttons - More compact
                  if (isOwner)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        SizedBox(
                          width: 32,
                          height: 32,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.edit, size: 18, color: Colors.blue),
                            onPressed: () => _onEditPressed(edukasi),
                            tooltip: 'Edit',
                          ),
                        ),
                        SizedBox(
                          width: 32,
                          height: 32,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                            onPressed: () => _deleteEdukasi(edukasi['id']),
                            tooltip: 'Hapus',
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

  Widget _buildImageWidget(Map<String, dynamic> edukasi) {
    final int? edukasiId = edukasi['id'];
    final String? imageUrl = edukasi['foto_url'];
    
    if (edukasiId == null) {
      return _buildPlaceholderImage();
    }

    // Try to load from foto_url first, then fallback to service method
    if (imageUrl != null && imageUrl.isNotEmpty) {
      return _buildNetworkImageWithFallback(imageUrl, edukasiId);
    } else {
      return _buildImageFromService(edukasiId);
    }
  }

  Widget _buildNetworkImageWithFallback(String imageUrl, int edukasiId) {
    return FutureBuilder<String?>(
      future: SecureStorage.getToken(),
      builder: (context, tokenSnapshot) {
        if (!tokenSnapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        return Image.network(
          imageUrl,
          fit: BoxFit.cover,
          headers: {
            'Authorization': 'Bearer ${tokenSnapshot.data}',
            'ngrok-skip-browser-warning': 'true',
            'Accept': '*/*',
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              color: Colors.grey[200],
              child: const Center(child: CircularProgressIndicator()),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            print('Network image error: $error');
            // Fallback to service method if network image fails
            return _buildImageFromService(edukasiId);
          },
        );
      },
    );
  }

  Widget _buildImageFromService(int edukasiId) {
    return FutureBuilder<Uint8List?>(
      future: EdukasiService.getImageBytes(edukasiId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            color: Colors.grey[200],
            child: const Center(child: CircularProgressIndicator()),
          );
        }
        
        if (snapshot.hasError) {
          print('Service image error: ${snapshot.error}');
          return _buildPlaceholderImage();
        }
        
        if (snapshot.hasData && snapshot.data != null) {
          return Image.memory(
            snapshot.data!,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              print('Memory image error: $error');
              return _buildPlaceholderImage();
            },
          );
        }
        
        return _buildPlaceholderImage();
      },
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: Colors.grey[200],
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.image,
              size: 32,
              color: Colors.grey[500],
            ),
            const SizedBox(height: 4),
            Text(
              'Gambar\ntidak tersedia',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onEditPressed(Map<String, dynamic> edukasi) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditTambahEdukasiScreen(edukasiData: edukasi),
      ),
    );
    if (result == true) {
      _loadEdukasi();
    }
  }
}

class _SearchDialog extends StatefulWidget {
  final String? initialQuery;

  const _SearchDialog({Key? key, this.initialQuery}) : super(key: key);

  @override
  __SearchDialogState createState() => __SearchDialogState();
}

class __SearchDialogState extends State<_SearchDialog> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Cari Edukasi'),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          hintText: 'Masukkan kata kunci...',
          border: OutlineInputBorder(),
        ),
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () {
            final query = _controller.text.trim();
            Navigator.pop(context, query.isEmpty ? null : query);
          },
          child: const Text('Cari'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}