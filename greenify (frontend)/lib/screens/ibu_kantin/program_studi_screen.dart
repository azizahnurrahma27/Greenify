import 'package:flutter/material.dart';
import '../../services/program_studi_service.dart';
import 'edit_tambah_program_studi_screen.dart';

class ProgramStudiScreen extends StatefulWidget {
  const ProgramStudiScreen({Key? key}) : super(key: key);

  @override
  State<ProgramStudiScreen> createState() => _ProgramStudiScreenState();
}

class _ProgramStudiScreenState extends State<ProgramStudiScreen> {
  final ProgramStudiService _service = ProgramStudiService();
  List<dynamic> _programStudi = [];

  @override
  void initState() {
    super.initState();
    _loadProgramStudi();
  }

  Future<void> _loadProgramStudi() async {
    try {
      final data = await _service.getProgramStudis();
      setState(() {
        _programStudi = data;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Program Studi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EditTambahProgramStudiScreen(),
                  ),
                ).then((_) => _loadProgramStudi()),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: _programStudi.length,
        itemBuilder: (context, index) {
          final item = _programStudi[index];
          return ListTile(
            title: Text(item['nama']),
            subtitle: Text(item['jenjang']),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed:
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => EditTambahProgramStudiScreen(
                                programStudi: item,
                              ),
                        ),
                      ).then((_) => _loadProgramStudi()),
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () async {
                    try {
                      await _service.deleteProgramStudi(item['id']);
                      _loadProgramStudi();
                    } catch (e) {}
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
