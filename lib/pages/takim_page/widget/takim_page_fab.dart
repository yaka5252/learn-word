import 'package:flutter/material.dart';
import 'package:learn_word/model/kelime.dart';
import 'package:learn_word/pages/takim_page/view_provider/takim_page_kelime_provider.dart';
import 'package:learn_word/pages/takim_page/view_provider/takim_page_provider.dart';
import 'package:provider/provider.dart';

class TakimPageFab extends StatelessWidget {
  const TakimPageFab({super.key});

  @override
  Widget build(BuildContext context) {
    final takimKelimeProvider =
        Provider.of<TakimPageKelimeProvider>(context, listen: true);
    final takimProvider =
        Provider.of<TakimPageProvider>(context, listen: false);

    Future<void> _showAddWordDialog(BuildContext context) async {
      TextEditingController engController = TextEditingController();
      TextEditingController trController = TextEditingController();

      // Dialog'un durumunu yönetmek için StatefulBuilder kullanıyoruz.
      await showDialog(
        context: context,
        builder: (context) {
          // isSaving değişkeni butondaki yüklenme durumunu kontrol edecek.
          bool isSaving = false;

          return StatefulBuilder(
            builder: (context, setState) {
              return Dialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text("Yeni Kelime",
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 15),
                      TextField(
                        controller: engController,
                        decoration: InputDecoration(
                          labelText: "English",
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: trController,
                        decoration: InputDecoration(
                          labelText: "Türkçe",
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // İptal butonu
                          Expanded(
                            child: Container(
                              height: 45,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.redAccent,
                                    Colors.orangeAccent
                                  ],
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
                                onPressed: () => Navigator.pop(context, false),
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
                                  colors: [
                                    Colors.blueAccent,
                                    Colors.purpleAccent
                                  ],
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
                                // İşlem devam ederken butonu devre dışı bırakıyoruz.
                                onPressed: isSaving
                                    ? null
                                    : () async {
                                        // Yükleme durumunu başlatıyoruz.
                                        setState(() {
                                          isSaving = true;
                                        });

                                        // Kelime ekleme işlemini gerçekleştiriyoruz.
                                        var kelime = await takimKelimeProvider
                                            .kelimeEkle(
                                                Kelime(
                                                    id: null,
                                                    sahibiId:
                                                        takimKelimeProvider
                                                            .userModel!.id!,
                                                    sira: 1,
                                                    tr: trController.text,
                                                    eng: engController.text),
                                                takimKelimeProvider
                                                    .mevcutTakim.id!);

                                        if (kelime != null) {
                                          takimProvider.containerExpanded[
                                              kelime.sira!] = true;
                                          takimProvider.containerKelimeleri[0]![
                                              kelime.sira!] ??= [];
                                          takimProvider.containerKelimeleri[0]![
                                                  kelime.sira!]!
                                              .add(kelime);

                                          takimProvider.containerGorunurMap[0]![
                                              kelime.sira!] = {
                                            'eng': true,
                                            'tr': true
                                          };

                                          // setState'i burada çağırmak yerine
                                          // Navigator.pop'tan sonra main widget'ta
                                          // durumu güncelleyebiliriz.
                                          // Bu setState ile sadece dialog güncellenecektir.
                                          // setState(() {});
                                        }

                                        // İşlem bittikten sonra yükleme durumunu sonlandırıyoruz.
                                        setState(() {
                                          isSaving = false;
                                        });

                                        // Diyalogu kapatıyoruz.
                                        Navigator.pop(context, true);
                                      },
                                // isSaving durumuna göre ya metin ya da yükleme göstergesi gösteriyoruz.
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
                  ),
                ),
              );
            },
          );
        },
      );
    }

    return Container(
      key: const ValueKey('add'),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(15)),
        gradient: LinearGradient(
          colors: [
            Color.fromARGB(255, 255, 135, 126),
            Color.fromARGB(255, 241, 161, 255)
            // Color.fromARGB(255, 255, 194, 103),
            // Color.fromARGB(255, 255, 120, 111)
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: FloatingActionButton(
        onPressed: () async {
          await _showAddWordDialog(context);
        },
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
