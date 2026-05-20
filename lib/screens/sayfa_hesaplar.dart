import 'package:flutter/material.dart';
import '../models/hesap.dart';

class SayfaHesaplar extends StatelessWidget {
  final List<Hesap> hesaplar;
  final Function(String, String) onEkle;
  final Function(String, bool) onSil;
  final Function(String) hesapBakiyesiGetir;

  const SayfaHesaplar({
    super.key,
    required this.hesaplar,
    required this.onEkle,
    required this.onSil,
    required this.hesapBakiyesiGetir,
  });

  void _yeniHesapEklePenceresi(BuildContext context) {
    final adCtl = TextEditingController();
    String secilenTur = 'Nakit';
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text("Hesap Ekle"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: adCtl,
                    decoration: const InputDecoration(
                      labelText: "Hesap Adı (Örn: Bonus Kart)",
                    ),
                  ),
                  const SizedBox(height: 20),
                  DropdownButton<String>(
                    value: secilenTur,
                    isExpanded: true,
                    items: ['Nakit', 'Banka', 'Kredi Kartı']
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (val) => setState(() => secilenTur = val!),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("İptal"),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (adCtl.text.isNotEmpty) {
                      onEkle(adCtl.text, secilenTur);
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00C897),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text("Ekle"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text("Hesaplarım"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.add_circle_outline,
              color: Color(0xFF00C897),
            ),
            onPressed: () => _yeniHesapEklePenceresi(context),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: hesaplar.length,
        itemBuilder: (context, index) {
          final hesap = hesaplar[index];
          final bakiye = hesapBakiyesiGetir(hesap.ad);
          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(15),
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF00C897).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  hesap.tur == 'Kredi Kartı'
                      ? Icons.credit_card
                      : (hesap.tur == 'Banka'
                            ? Icons.account_balance
                            : Icons.wallet),
                  color: const Color(0xFF00C897),
                ),
              ),
              title: Text(
                hesap.ad,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              subtitle: Text(hesap.tur),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "${bakiye.toStringAsFixed(2)} ₺",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 5),
                  GestureDetector(
                    onTap: () => onSil(hesap.id, true),
                    child: const Icon(
                      Icons.delete_outline,
                      color: Colors.grey,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
