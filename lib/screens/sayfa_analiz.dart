import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/islem.dart';

class SayfaAnaliz extends StatefulWidget {
  final List<Islem> islemler;
  const SayfaAnaliz({super.key, required this.islemler});
  @override
  State<SayfaAnaliz> createState() => _SayfaAnalizState();
}

class _SayfaAnalizState extends State<SayfaAnaliz> {
  bool giderGoster = true;
  @override
  Widget build(BuildContext context) {
    Map<String, double> dataMap = {};
    double toplamTutar = 0;
    for (var islem in widget.islemler) {
      if (islem.giderMi == giderGoster) {
        dataMap[islem.kategori] = (dataMap[islem.kategori] ?? 0) + islem.tutar;
        toplamTutar += islem.tutar;
      }
    }
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text("Harcama Analizi"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => giderGoster = true),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: giderGoster
                            ? Colors.redAccent
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Center(
                        child: Text(
                          "Giderler",
                          style: TextStyle(
                            color: giderGoster ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => giderGoster = false),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: !giderGoster ? Colors.green : Colors.transparent,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Center(
                        child: Text(
                          "Gelirler",
                          style: TextStyle(
                            color: !giderGoster ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: dataMap.isEmpty
                ? const Center(child: Text("Bu alanda henüz veri yok."))
                : PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 60,
                      sections: dataMap.entries.map((entry) {
                        final color =
                            Colors.primaries[dataMap.keys.toList().indexOf(
                                  entry.key,
                                ) %
                                Colors.primaries.length];
                        final yuzde = (entry.value / toplamTutar * 100)
                            .toStringAsFixed(0);
                        return PieChartSectionData(
                          color: color,
                          value: entry.value,
                          title: '$yuzde%',
                          radius: 60,
                          titleStyle: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          badgeWidget: _Badge(entry.key, color),
                          badgePositionPercentageOffset: 1.3,
                        );
                      }).toList(),
                    ),
                  ),
          ),
          Container(
            height: 200,
            padding: const EdgeInsets.all(20),
            child: ListView(
              children: dataMap.entries.map((e) {
                final color =
                    Colors.primaries[dataMap.keys.toList().indexOf(e.key) %
                        Colors.primaries.length];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        e.key,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      Text("${e.value.toStringAsFixed(0)} ₺"),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color color;
  const _Badge(this.text, this.color);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2)],
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
