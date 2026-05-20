import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

// Importlar (Kendi yazdığımız dosyalar)
import '../models/islem.dart';
import '../models/hesap.dart';
import '../utils/sabitler.dart';
import 'sayfa_ozet.dart';
import 'sayfalar_diger.dart';
import 'sayfa_hesaplar.dart';
import 'sayfa_analiz.dart';

class AnaEkran extends StatefulWidget {
  const AnaEkran({super.key});

  @override
  State<AnaEkran> createState() => _AnaEkranState();
}

class _AnaEkranState extends State<AnaEkran> {
  int _seciliSayfaIndex = 0;
  final PageController _pageController = PageController();

  List<Islem> islemler = [];
  List<Hesap> hesaplar = [
    Hesap(id: '1', ad: 'Nakit Cüzdan', tur: 'Nakit'),
    Hesap(id: '2', ad: 'Ziraat Bankası', tur: 'Banka'),
  ];

  final adController = TextEditingController();
  final fiyatController = TextEditingController();
  bool yeniKayitGiderMi = true;
  String? secilenHesapAdi;
  String? secilenKategori;

  // --- DOSYA İŞLEMLERİ (.then yöntemi ile) ---
  Future<String> get _dosyaYolu async {
    final klasor = await getApplicationDocumentsDirectory();
    return klasor.path;
  }

  void verileriKaydet() {
    _dosyaYolu.then((yol) {
      File(
        '$yol/islemler_v5.json',
      ).writeAsString(jsonEncode(islemler.map((e) => e.toMap()).toList()));
      File(
        '$yol/hesaplar_v1.json',
      ).writeAsString(jsonEncode(hesaplar.map((e) => e.toMap()).toList()));
    });
  }

  void verileriYukle() {
    _dosyaYolu.then((yol) {
      try {
        final dosyaIslem = File('$yol/islemler_v5.json');
        dosyaIslem.exists().then((varMi) {
          if (varMi) {
            dosyaIslem.readAsString().then((icerik) {
              setState(() {
                islemler = (jsonDecode(icerik) as List)
                    .map((e) => Islem.fromMap(e))
                    .toList();
              });
            });
          }
        });

        final dosyaHesap = File('$yol/hesaplar_v1.json');
        dosyaHesap.exists().then((varMi) {
          if (varMi) {
            dosyaHesap.readAsString().then((icerik) {
              setState(() {
                hesaplar = (jsonDecode(icerik) as List)
                    .map((e) => Hesap.fromMap(e))
                    .toList();
              });
            });
          }
        });
      } catch (e) {
        debugPrint("Hata: $e");
      }
    });
  }

  // --- FONKSİYONLAR ---
  void islemEkle() {
    if (fiyatController.text.isEmpty ||
        secilenHesapAdi == null ||
        secilenKategori == null)
      return;

    setState(() {
      islemler.add(
        Islem(
          id: DateTime.now().toString(),
          ad: adController.text.isEmpty ? secilenKategori! : adController.text,
          tutar: double.parse(fiyatController.text),
          giderMi: yeniKayitGiderMi,
          kategori: secilenKategori!,
          tarih: DateTime.now(),
          hesapAdi: secilenHesapAdi!,
        ),
      );
      verileriKaydet();
    });

    adController.clear();
    fiyatController.clear();
    secilenHesapAdi = null;
    secilenKategori = null;
    Navigator.pop(context);
  }

  void hesapEkle(String ad, String tur) {
    setState(() {
      hesaplar.add(Hesap(id: DateTime.now().toString(), ad: ad, tur: tur));
      verileriKaydet();
    });
  }

  void silmeIslemi(String id, bool hesapMi) {
    setState(() {
      if (hesapMi) {
        hesaplar.removeWhere((h) => h.id == id);
      } else {
        islemler.removeWhere((i) => i.id == id);
      }
      verileriKaydet();
    });
  }

  double hesapBakiyesiGetir(String hesapAdi) {
    double giris = islemler
        .where((i) => i.hesapAdi == hesapAdi && !i.giderMi)
        .fold(0, (sum, i) => sum + i.tutar);
    double cikis = islemler
        .where((i) => i.hesapAdi == hesapAdi && i.giderMi)
        .fold(0, (sum, i) => sum + i.tutar);
    return giris - cikis;
  }

  double get toplamVarlik {
    double toplam = 0;
    for (var h in hesaplar) {
      toplam += hesapBakiyesiGetir(h.ad);
    }
    return toplam;
  }

  @override
  void initState() {
    super.initState();
    verileriYukle();
  }

  // --- ANA ARAYÜZ UI ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: _islemEklePenceresiAc,
        backgroundColor: const Color(0xFF00C897),
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),

      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 0),
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              Expanded(
                child: _buildNavItem(
                  0,
                  Icons.dashboard_outlined,
                  Icons.dashboard,
                  "Özet",
                ),
              ),
              Expanded(
                child: _buildNavItem(
                  1,
                  Icons.account_balance_wallet_outlined,
                  Icons.account_balance_wallet,
                  "Hesaplar",
                ),
              ),
              const SizedBox(width: 48), // FAB Boşluğu
              Expanded(
                child: _buildNavItem(
                  2,
                  Icons.pie_chart_outline,
                  Icons.pie_chart,
                  "Analiz",
                ),
              ),
              Expanded(
                child: _buildNavItem(
                  3,
                  Icons.more_horiz_outlined,
                  Icons.more_horiz,
                  "Diğer",
                ),
              ),
            ],
          ),
        ),
      ),

      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (i) => setState(() => _seciliSayfaIndex = i),
        children: [
          SayfaOzet(
            hesaplar: hesaplar,
            islemler: islemler,
            toplamVarlik: toplamVarlik,
            hesapBakiyesiGetir: hesapBakiyesiGetir,
            onSil: silmeIslemi,
          ),
          SayfaHesaplar(
            hesaplar: hesaplar,
            onEkle: hesapEkle,
            onSil: silmeIslemi,
            hesapBakiyesiGetir: hesapBakiyesiGetir,
          ),
          SayfaAnaliz(islemler: islemler),
          const SayfaDiger(),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    IconData iconOutlined,
    IconData iconFilled,
    String label,
  ) {
    bool isSelected = _seciliSayfaIndex == index;
    return InkWell(
      onTap: () {
        setState(() {
          _seciliSayfaIndex = index;
          _pageController.jumpToPage(index);
        });
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isSelected ? iconFilled : iconOutlined,
            color: isSelected ? const Color(0xFF00C897) : Colors.grey,
            size: 26,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: isSelected ? const Color(0xFF00C897) : Colors.grey,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  void _islemEklePenceresiAc() {
    if (hesaplar.isNotEmpty && secilenHesapAdi == null)
      secilenHesapAdi = hesaplar.first.ad;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            Map<String, IconData> aktifKategoriler = yeniKayitGiderMi
                ? giderKategorileri
                : gelirKategorileri;
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                left: 20,
                right: 20,
                top: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: Text(
                      "Yeni İşlem",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _toggleButton(
                            "Gelir",
                            !yeniKayitGiderMi,
                            Colors.green,
                            () => setSheetState(() {
                              yeniKayitGiderMi = false;
                              secilenKategori = null;
                            }),
                          ),
                        ),
                        Expanded(
                          child: _toggleButton(
                            "Gider",
                            yeniKayitGiderMi,
                            Colors.redAccent,
                            () => setSheetState(() {
                              yeniKayitGiderMi = true;
                              secilenKategori = null;
                            }),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: "Hesap",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: secilenHesapAdi,
                              isExpanded: true,
                              items: hesaplar
                                  .map(
                                    (h) => DropdownMenuItem(
                                      value: h.ad,
                                      child: Text(h.ad),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) =>
                                  setSheetState(() => secilenHesapAdi = val),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: fiyatController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: "Tutar",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    "Kategori",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 80,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: aktifKategoriler.entries.map((entry) {
                        bool isSelected = secilenKategori == entry.key;
                        return GestureDetector(
                          onTap: () =>
                              setSheetState(() => secilenKategori = entry.key),
                          child: Container(
                            margin: const EdgeInsets.only(right: 15),
                            child: Column(
                              children: [
                                CircleAvatar(
                                  radius: 25,
                                  backgroundColor: isSelected
                                      ? (yeniKayitGiderMi
                                            ? Colors.redAccent
                                            : Colors.green)
                                      : Colors.grey.shade200,
                                  child: Icon(
                                    entry.value,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  entry.key,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  TextField(
                    controller: adController,
                    decoration: InputDecoration(
                      hintText: "Açıklama (Opsiyonel)",
                      prefixIcon: const Icon(Icons.note_alt_outlined),
                      border: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: islemEkle,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00C897),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: const Text(
                        "KAYDET",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _toggleButton(
    String text,
    bool isActive,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              color: isActive ? Colors.white : Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
