import 'package:flutter/material.dart';
import 'package:learn_word/pages/ana_sayfa/view_provider/ana_sayfa_provider.dart';
import 'package:learn_word/pages/takim_page/view_provider/takim_page_provider.dart'
    hide ViewState;
import 'package:provider/provider.dart';

class TakimSettingsButton extends StatelessWidget {
  const TakimSettingsButton({super.key});

  @override
  Widget build(BuildContext context) {
    final TakimPageProvider _takimProvider =
        Provider.of<TakimPageProvider>(context, listen: false);

    final AnaSayfaProvider _anaSayfaProvider =
        Provider.of<AnaSayfaProvider>(context, listen: false);
    Future<bool?> _showLeaveTeamDialog(
        BuildContext context, String mevcutTakimId) async {
      return showDialog<bool>(
        context: context,
        builder: (context) {
          // StatefulBuilder burada!
          return StatefulBuilder(
            builder: (context, setState) {
              bool isLeavingTeam = false;

              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                title: Text(
                  "Takımdan Ayrıl",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: const Color.fromARGB(255, 178, 30, 241),
                  ),
                ),
                content: Text(
                  "Bu takımdan çıkmak istediğinize emin misiniz?",
                  style: TextStyle(fontSize: 16, color: Colors.black87),
                ),
                actionsAlignment: MainAxisAlignment.spaceEvenly,
                actions: [
                  // Hayır butonu
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context, false); // İşlem yapılmadı
                    },
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.orange, Colors.deepOrangeAccent],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        child: Text(
                          "Hayır",
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),

                  // Evet butonu (İşlem sırasında dönen daire)
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: isLeavingTeam
                        // ignore: dead_code
                        ? null // İşlem devam ederken butonu devre dışı bırak
                        : () async {
                            setState(() {
                              isLeavingTeam = true; // Durumu güncelliyoruz
                            });
                            try {
                              await _takimProvider.takimdanCik(mevcutTakimId);
                              _anaSayfaProvider.takimlar.removeWhere(
                                  (takim) => takim.id == mevcutTakimId);
                              _anaSayfaProvider.state = ViewState.Idle;

                              Navigator.pop(
                                  context, true); // Başarılı, 'true' döndür
                            } catch (e) {
                              Navigator.pop(
                                  context, false); // Hata oldu, 'false' döndür
                            }
                          },
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.blueAccent, Colors.purpleAccent],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        child: isLeavingTeam
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                "Evet",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold),
                              ),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      );
    }

    return IconButton(
      icon: Icon(Icons.settings, color: Colors.black87),
      onPressed: () async {
        bool? deger =
            await _showLeaveTeamDialog(context, _takimProvider.mevcutTakim.id!);
        if (deger == true) {
          Navigator.pop(context, _takimProvider.mevcutTakim.id);
        }
      },
    );
  }
}
