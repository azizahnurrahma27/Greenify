import 'package:flutter/material.dart';
import '../../services/pemenang_spin_service.dart';

class KlaimPemenangScreen extends StatefulWidget {
  final Map<String, dynamic> winner;
  const KlaimPemenangScreen({Key? key, required this.winner}) : super(key: key);

  @override
  State<KlaimPemenangScreen> createState() => _KlaimPemenangScreenState();
}

class _KlaimPemenangScreenState extends State<KlaimPemenangScreen> {
  bool _loading = false;
  String? _message;
  late Map<String, dynamic> _winner;

  @override
  void initState() {
    super.initState();
    _winner = widget.winner;
  }

  Future<void> _klaim() async {
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      final updated = await PemenangSpinService().claimWinner(_winner['id']);
      setState(() {
        _winner = updated ?? _winner;
        _message = 'Berhasil klaim hadiah!';
      });
      // Jika klaim berhasil, pop tanpa pesan error
      Navigator.of(context).pop('');
    } catch (e) {
      setState(() {
        _message = e.toString().replaceFirst('Exception: ', '');
      });
      // Jika klaim gagal, pop dengan pesan error
      Navigator.of(context).pop(_message);
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final mahasiswa = _winner['mahasiswa'];
    final user = mahasiswa?['user'];
    final klaim = _winner['klaim'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Klaim Pemenang Spin'),
        backgroundColor: const Color(0xFF8BC34A),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pemenang Minggu Ini',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 16),
            Card(
              color: const Color(0xFF8BC34A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: const Icon(
                  Icons.emoji_events,
                  color: Colors.white,
                  size: 36,
                ),
                title: Text(
                  user?['name'] ?? '-',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle:
                    user?['email'] != null
                        ? Text(
                          user?['email'],
                          style: const TextStyle(color: Colors.white70),
                        )
                        : null,
                trailing: Chip(
                  label: Text(
                    klaim == 'sudah' ? 'SUDAH DIKLAIM' : 'BELUM DIKLAIM',
                    style: TextStyle(
                      color: klaim == 'sudah' ? Colors.white : Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor:
                      klaim == 'sudah' ? Colors.green : Colors.yellow,
                ),
              ),
            ),
            const SizedBox(height: 32),
            if (_message != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  _message!,
                  style: TextStyle(
                    color:
                        _message!.contains('Berhasil')
                            ? Colors.green
                            : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            if (klaim == 'belum')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon:
                      _loading
                          ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                          : const Icon(Icons.check),
                  label: const Text('Klaim Hadiah'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8BC34A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: _loading ? null : _klaim,
                ),
              ),
            if (klaim == 'sudah')
              const Center(
                child: Text(
                  'Hadiah sudah diklaim.',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
