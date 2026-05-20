class Islem {
  String id;
  String ad;
  double tutar;
  bool giderMi;
  String kategori;
  DateTime tarih;
  String hesapAdi;

  Islem({
    required this.id,
    required this.ad,
    required this.tutar,
    required this.giderMi,
    required this.kategori,
    required this.tarih,
    required this.hesapAdi,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ad': ad,
      'tutar': tutar,
      'giderMi': giderMi,
      'kategori': kategori,
      'tarih': tarih.toIso8601String(),
      'hesapAdi': hesapAdi,
    };
  }

  factory Islem.fromMap(Map<String, dynamic> map) {
    return Islem(
      id: map['id'],
      ad: map['ad'],
      tutar: map['tutar'],
      giderMi: map['giderMi'],
      kategori: map['kategori'] ?? 'Diğer',
      tarih: map['tarih'] != null
          ? DateTime.parse(map['tarih'])
          : DateTime.now(),
      hesapAdi: map['hesapAdi'] ?? 'Nakit',
    );
  }
}
