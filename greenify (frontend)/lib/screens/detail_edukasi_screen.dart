import 'package:flutter/material.dart';
import '../utils/secure_storage.dart';
import '../providers/auth_provider.dart';
import '../services/mahasiswa_service.dart';
import '../services/edukasi_service.dart';
import 'package:provider/provider.dart';
import 'profile_screen.dart';
import 'edukasi_screen.dart';

class DetailEdukasiScreen extends StatefulWidget {
  final Map<String, dynamic> edukasi;

  const DetailEdukasiScreen({Key? key, required this.edukasi})
    : super(key: key);

  @override
  _DetailEdukasiScreenState createState() => _DetailEdukasiScreenState();
}

class _DetailEdukasiScreenState extends State<DetailEdukasiScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _hasEarnedCoin = false;
  double _progress = 0.0;
  List<dynamic> _relatedEdukasi = [];
  int _earnedCoins = 0;
  static int _totalEarnedCoins = 0; // Static to persist between instances

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadRelatedEdukasi();
    _earnedCoins = _totalEarnedCoins;
  }

  Future<void> _loadRelatedEdukasi() async {
    final result = await EdukasiService.getAllEdukasi();
    if (result['success']) {
      setState(() {
        _relatedEdukasi =
            (result['data'] as List)
                .where((e) => e['id'] != widget.edukasi['id'])
                .take(3)
                .toList();
      });
    }
  }

  void _onScroll() {
    if (_hasEarnedCoin) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    final newProgress = (currentScroll / maxScroll).clamp(0.0, 1.0);

    setState(() => _progress = newProgress);

    if (_progress >= 0.95 && !_hasEarnedCoin) {
      _awardCoin();
    }
  }

  Future<void> _awardCoin() async {
    setState(() => _hasEarnedCoin = true);
    try {
      final result = await MahasiswaService().updateCoin();
      if (result && mounted) {
        setState(() {
          _earnedCoins++;
          _totalEarnedCoins++;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Selamat! Anda mendapatkan 1 koin!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('Error awarding coin: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final authProvider = Provider.of<AuthProvider>(context);
    final isMahasiswa = authProvider.user?.role == 'mahasiswa';

    return Scaffold(
      body: Stack(
        children: [
          // Full screen background image
          SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: _buildHeaderImage(),
          ),

          // Back button
          SafeArea(
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => EdukasiScreen()),
                );
              },
            ),
          ),

          // Content overlay
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: [
                // Reduced space for image
                SizedBox(height: screenSize.height * 0.15),

                // Content Container
                Container(
                  width: screenSize.width * 0.9,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        widget.edukasi['judul'],
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Author info with smaller size
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 12,
                            backgroundColor: Colors.green[100],
                            child: const Icon(
                              Icons.person,
                              color: Colors.green,
                              size: 14,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            widget.edukasi['user']?['name'] ?? 'Pengguna',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),
                      const Divider(height: 1),
                      const SizedBox(height: 20),

                      // Content with improved readability
                      Text(
                        widget.edukasi['isi'],
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.8,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
                // Add bottom padding for scrolling
                const SizedBox(height: 32),

                // Related Edukasi Section
                if (_relatedEdukasi.isNotEmpty)
                  Container(
                    width: screenSize.width * 0.9,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 24,
                    ),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Edukasi Lainnya',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ...(_relatedEdukasi.map(
                          (edukasi) => InkWell(
                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) =>
                                          DetailEdukasiScreen(edukasi: edukasi),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: SizedBox(
                                      width: 60,
                                      height: 60,
                                      child: _buildImageWithAuth(
                                        edukasi['id'],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      edukasi['judul'],
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Coin Progress Indicator for Mahasiswa
          if (isMahasiswa)
            Positioned(
              top: MediaQuery.of(context).padding.top + 10,
              right: 10,
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProfileScreen(),
                    ),
                  );
                },
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        shape: BoxShape.circle,
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 48,
                            height: 48,
                            child: CircularProgressIndicator(
                              value: _progress,
                              backgroundColor: Colors.grey[300],
                              valueColor: AlwaysStoppedAnimation<Color>(
                                _hasEarnedCoin ? Colors.amber : Colors.green,
                              ),
                              strokeWidth: 4,
                            ),
                          ),
                          Icon(
                            Icons.monetization_on,
                            color: _hasEarnedCoin ? Colors.amber : Colors.grey,
                            size: 24,
                          ),
                        ],
                      ),
                    ),
                    if (_earnedCoins > 0)
                      Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.amber.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '+$_earnedCoins',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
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

  Widget _buildHeaderImage() {
    // Check if edukasi has an id to construct the proper image URL
    final int? edukasiId = widget.edukasi['id'];
    if (edukasiId == null) {
      return Container(
        color: Colors.grey[200],
        child: const Icon(
          Icons.image_not_supported,
          size: 50,
          color: Colors.grey,
        ),
      );
    }

    return FutureBuilder<String?>(
      future: SecureStorage.getToken(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        // Use the EdukasiService.getImageUrl() method
        final String imageUrl = EdukasiService.getImageUrl(edukasiId);
        print('Loading header image from URL: $imageUrl');

        return Image.network(
          imageUrl,
          fit: BoxFit.cover,
          headers: {'Authorization': 'Bearer ${snapshot.data}'},
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              color: Colors.grey[200],
              child: const Center(child: CircularProgressIndicator()),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            print('Error loading header image: $error');
            return Container(
              color: Colors.grey[200],
              child: const Icon(Icons.error_outline, size: 50, color: Colors.grey),
            );
          },
        );
      },
    );
  }

  Widget _buildImageWithAuth(int edukasiId) {
    return FutureBuilder<String?>(
      future: SecureStorage.getToken(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        // Use the EdukasiService.getImageUrl() method
        final String imageUrl = EdukasiService.getImageUrl(edukasiId);
        print('Loading related image from URL: $imageUrl');

        return Image.network(
          imageUrl,
          fit: BoxFit.cover,
          headers: {'Authorization': 'Bearer ${snapshot.data}'},
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              color: Colors.grey[200],
              child: const Center(child: CircularProgressIndicator()),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            print('Error loading related image: $error');
            return Container(
              color: Colors.grey[200],
              child: const Icon(Icons.error_outline, size: 30, color: Colors.grey),
            );
          },
        );
      },
    );
  }
}