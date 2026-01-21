import 'package:flutter/material.dart';
import '../services/dosen_service.dart';

class ProfileDosenFormScreen extends StatefulWidget {
  final bool isInitialSetup;
  final VoidCallback? onComplete;

  const ProfileDosenFormScreen({
    Key? key,
    this.isInitialSetup = false,
    this.onComplete,
  }) : super(key: key);

  @override
  State<ProfileDosenFormScreen> createState() => _ProfileDosenFormScreenState();
}

class _ProfileDosenFormScreenState extends State<ProfileDosenFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _nidnController = TextEditingController();
  bool _isLoading = false;
  String _status = 'Aktif';

  @override
  void dispose() {
    _namaController.dispose();
    _nidnController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        final result = await DosenService().createDosenProfile(
          nama: _namaController.text,
          nidn: _nidnController.text,
          status: _status,
        );

        if (result['success']) {
          if (widget.isInitialSetup && widget.onComplete != null) {
            widget.onComplete!();
          } else {
            Navigator.pop(context, true);
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(result['message'])));
          }
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isInitialSetup ? 'Complete Your Profile' : 'Edit Profile',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nidnController,
                decoration: const InputDecoration(labelText: 'NIDN'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your NIDN';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items:
                    ['Aktif', 'Tidak Aktif'].map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                onChanged: (newValue) {
                  setState(() {
                    _status = newValue!;
                  });
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitForm,
                  child:
                      _isLoading
                          ? const CircularProgressIndicator()
                          : const Text('Submit'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
