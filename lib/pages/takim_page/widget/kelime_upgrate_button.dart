import 'package:flutter/material.dart';
import 'package:learn_word/model/kelime.dart';
import 'package:learn_word/pages/takim_page/view_provider/takim_page_kelime_provider.dart';
import 'package:learn_word/pages/takim_page/view_provider/takim_page_provider.dart';
import 'package:provider/provider.dart';

class KelimeUpgrateButton extends StatefulWidget {
  final int selectedTab;
  final Kelime kelime;
  const KelimeUpgrateButton(
      {super.key, required this.selectedTab, required this.kelime});

  @override
  State<KelimeUpgrateButton> createState() => _KelimeUpgrateButtonState();
}

class _KelimeUpgrateButtonState extends State<KelimeUpgrateButton> {
  @override
  Widget build(BuildContext context) {
    Future<void> _showUpgradeWordDialog(
        BuildContext context, Kelime kelime) async {
      TextEditingController engController =
          TextEditingController(text: kelime.eng);
      TextEditingController trController =
          TextEditingController(text: kelime.tr);
      final _takimKelimeProvider =
          Provider.of<TakimPageKelimeProvider>(context, listen: false);
      final _takimProvider =
          Provider.of<TakimPageProvider>(context, listen: false);

      await showDialog(
        context: context,
        builder: (context) {
          bool isDeleting = false;
          bool isSaving = false;

          return StatefulBuilder(
            builder: (context, setState) {
              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                title: Text(
                  "Kelimeyi Düzenle",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.shade800,
                  ),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: engController,
                      decoration: InputDecoration(
                        labelText: "English",
                        prefixIcon: Icon(Icons.language, color: Colors.orange),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),
                    TextField(
                      controller: trController,
                      decoration: InputDecoration(
                        labelText: "Türkçe",
                        prefixIcon:
                            Icon(Icons.translate, color: Colors.deepOrange),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ],
                ),
                actionsAlignment: MainAxisAlignment.start,
                actions: [
                  // Çöp kovası
                  Row(
                    children: [
                      IconButton(
                        icon: isDeleting
                            ? SizedBox(
                                width: 26,
                                height: 26,
                                child: CircularProgressIndicator(
                                  color: Colors.redAccent,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : Icon(Icons.delete,
                                color: Colors.redAccent, size: 26),
                        onPressed: isDeleting
                            ? null
                            : () async {
                                setState(() {
                                  isDeleting = true;
                                });
                                // DİKKAT: Bu kod Firebase işleminin başarısız olması durumunda
                                // uygulamada hataya neden olabilir. Hata yönetimi için
                                // try-catch kullanılması önerilir.
                                await _takimKelimeProvider.kelimeSil(
                                    kelime.id!, _takimProvider.mevcutTakim.id!);
                                _takimProvider
                                    .containerKelimeleri[0]![kelime.sira]!
                                    .removeWhere(
                                  (element) => element.id == kelime.id,
                                );
                                setState(() {
                                  isDeleting = false;
                                });
                                Navigator.pop(context);
                              },
                      ),
                      SizedBox(
                        width: 20,
                      ),
                      Expanded(
                        child: Container(
                          height: 45,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.redAccent, Colors.orangeAccent],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: () => Navigator.pop(context),
                            child: const Text("İptal",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Kaydet butonu
                      Expanded(
                        child: Container(
                          height: 45,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.blueAccent, Colors.purpleAccent],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: isSaving
                                ? null
                                : () async {
                                    setState(() {
                                      isSaving = true;
                                    });
                                    // DİKKAT: Bu kod Firebase işleminin başarısız olması durumunda
                                    // uygulamada hataya neden olabilir. Hata yönetimi için
                                    // try-catch kullanılması önerilir.
                                    kelime.eng = engController.text;
                                    kelime.tr = trController.text;
                                    await _takimKelimeProvider.kelimeDuzenle(
                                        kelime, _takimProvider.mevcutTakim.id!);
                                    setState(() {
                                      isSaving = false;
                                    });
                                    Navigator.pop(context);
                                  },
                            child: isSaving
                                ? SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text("Kaydet",
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          );
        },
      );
    }

    return Container(
      width: 43,
      height: 33,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color.fromARGB(255, 198, 165, 255),
            Color.fromARGB(255, 253, 182, 160),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Center(
        child: IconButton(
          icon: Icon(
            Icons.arrow_forward,
            color: Colors.white,
            size: 15,
          ),
          onPressed: widget.selectedTab != 0
              ? null
              : () async {
                  await _showUpgradeWordDialog(context, widget.kelime);
                },
        ),
      ),
    );
  }
}
