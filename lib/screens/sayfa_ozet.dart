import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/hesap.dart';
import '../models/islem.dart';
import '../utils/sabitler.dart'; // İkonları buradan alacak

class SayfaOzet extends StatelessWidget {
  final List<Hesap> hesaplar;
  final List<Islem> islemler;
  final double toplamVarlik;
  final Function(String) hesapBakiyesiGetir;
  final Function(String, bool) onSil;

  const SayfaOzet({
    super.key,
    required this.hesaplar,
    required this.islemler,
    required this.toplamVarlik,
    required this.hesapBakiyesiGetir,
    required this.onSil,
  });

  @override
  Widget build(BuildContext context) {
    double toplamGelir = islemler
        .where((i) => !i.giderMi)
        .fold(0, (sum, i) => sum + i.tutar);
    double toplamGider = islemler
        .where((i) => i.giderMi)
        .fold(0, (sum, i) => sum + i.tutar);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bakiye Kartı
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(20, 60, 20, 20),
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00C897), Color(0xFF009F75)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00C897).withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  "Toplam Varlığım",
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 10),
                Text(
                  "${toplamVarlik.toStringAsFixed(2)} ₺",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildMiniStat(
                      Icons.arrow_downward,
                      "Gelir",
                      "+${toplamGelir.toStringAsFixed(0)} ₺",
                    ),
                    Container(height: 30, width: 1, color: Colors.white24),
                    _buildMiniStat(
                      Icons.arrow_upward,
                      "Gider",
                      "-${toplamGider.toStringAsFixed(0)} ₺",
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 5),
            child: Text(
              "Hesaplarım",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),

          // Hesap Kartları
          SizedBox(
            height: 140,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              scrollDirection: Axis.horizontal,
              itemCount: hesaplar.length,
              itemBuilder: (context, index) {
                final hesap = hesaplar[index];
                final bakiye = hesapBakiyesiGetir(hesap.ad);
                return Container(
                  width: 150,
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.shade200,
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                    border: Border.all(color: Colors.grey.shade100),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00C897).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          hesap.tur == 'Nakit'
                              ? Icons.wallet
                              : (hesap.tur == 'Banka'
                                    ? Icons.account_balance
                                    : Icons.credit_card),
                          color: const Color(0xFF00C897),
                          size: 24,
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hesap.ad,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "${bakiye.toStringAsFixed(0)} ₺",
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          const Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Text(
              "Son Hareketler",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),

          // Liste
          ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: islemler.length > 10 ? 10 : islemler.length,
            itemBuilder: (context, index) {
              final islem = islemler[islemler.length - 1 - index];
              IconData katIcon =
                  (islem.giderMi
                      ? giderKategorileri[islem.kategori]
                      : gelirKategorileri[islem.kategori]) ??
                  Icons.error;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.shade100,
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: islem.giderMi
                        ? const Color(0xFFFFE5E5)
                        : const Color(0xFFE5F9F2),
                    child: Icon(
                      katIcon,
                      color: islem.giderMi
                          ? Colors.redAccent
                          : const Color(0xFF00C897),
                      size: 20,
                    ),
                  ),
                  title: Text(
                    islem.ad,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  subtitle: Text(
                    "${islem.hesapAdi} • ${DateFormat('dd MMM').format(islem.tarih)}",
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "${islem.giderMi ? '-' : '+'}${islem.tutar.toStringAsFixed(0)} ₺",
                        style: TextStyle(
                          color: islem.giderMi
                              ? Colors.redAccent
                              : const Color(0xFF00C897),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => onSil(islem.id, false),
                        child: Icon(
                          Icons.delete_outline,
                          color: Colors.grey.shade400,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildMiniStat(IconData icon, String title, String amount) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white70, size: 16),
            const SizedBox(width: 5),
            Text(
              title,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          amount,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}
