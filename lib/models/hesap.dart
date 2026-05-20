class Hesap {
  String id;
  String ad;
  String tur;

  Hesap({required this.id, required this.ad, required this.tur});

  Map<String, dynamic> toMap() => {'id': id, 'ad': ad, 'tur': tur};

  factory Hesap.fromMap(Map<String, dynamic> map) {
    return Hesap(id: map['id'], ad: map['ad'], tur: map['tur']);
  }
}
