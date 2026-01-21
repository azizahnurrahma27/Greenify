// models/bahan_baku.dart
class BahanBaku {
  final int? id;
  final String namaBahan;
  final String jumlahBahan;
  final String satuan;
  final double? kalori;
  final double? protein;
  final double? karbohidrat;
  final double? lemak;
  final double jejakKarbon;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  BahanBaku({
    this.id,
    required this.namaBahan,
    required this.jumlahBahan,
    required this.satuan,
    this.kalori,
    this.protein,
    this.karbohidrat,
    this.lemak,
    required this.jejakKarbon,
    this.createdAt,
    this.updatedAt,
  });

  factory BahanBaku.fromJson(Map<String, dynamic> json) {
    return BahanBaku(
      id: json['id'],
      namaBahan: json['nama_bahan'] ?? '',
      jumlahBahan: json['jumlah_bahan'] ?? '',
      satuan: json['satuan'] ?? 'gram',
      kalori: json['kalori'] != null ? double.tryParse(json['kalori'].toString()) : null,
      protein: json['protein'] != null ? double.tryParse(json['protein'].toString()) : null,
      karbohidrat: json['karbohidrat'] != null ? double.tryParse(json['karbohidrat'].toString()) : null,
      lemak: json['lemak'] != null ? double.tryParse(json['lemak'].toString()) : null,
      jejakKarbon: double.tryParse(json['jejak_karbon'].toString()) ?? 0.0,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama_bahan': namaBahan,
      'jumlah_bahan': jumlahBahan,
      'satuan': satuan,
      'kalori': kalori,
      'protein': protein,
      'karbohidrat': karbohidrat,
      'lemak': lemak,
      'jejak_karbon': jejakKarbon,
    };
  }
}
