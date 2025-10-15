import 'package:flutter/material.dart';
import 'package:learn_word/model/duello.dart';
import 'package:learn_word/model/kelime.dart';
import 'package:learn_word/pages/duello_page/duello_page.dart';
import 'package:learn_word/pages/loading_overlay.dart';
import 'package:learn_word/pages/takim_page/view_provider/takim_page_duello_provider.dart';
import 'package:provider/provider.dart';

class TakimPageDuelloPage extends StatelessWidget {
  final List<Kelime> kelimeler;
  const TakimPageDuelloPage({super.key, required this.kelimeler});

  @override
  Widget build(BuildContext context) {
    TakimPageDuelloProvider _takimDuelloProvider =
        Provider.of(context, listen: false);

    Widget _gradientButton({
      required VoidCallback onTap,
      required IconData icon,
      required String text,
    }) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              colors: [Colors.deepPurple, Colors.blueAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.blueAccent.withOpacity(0.4),
                blurRadius: 8,
                offset: Offset(0, 3),
              )
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white),
              SizedBox(width: 8),
              Text(
                text,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return FutureBuilder(
        future: _takimDuelloProvider
            .getAllDuello(_takimDuelloProvider.mevcutTakim.id!),
        builder: (context, snapshot) {
          Widget widget = Text("No data availableee");

          if (snapshot.connectionState == ConnectionState.waiting) {
            widget = LoadingOverlay(message: "Düellolar Yükleniyor..");
          }
          if (snapshot.hasError) {
            widget = Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            widget = Center(child: Text('No data available'));
          }
          if (snapshot.hasData) {
            List<Duello> duellolar = snapshot.data!;
            widget = duellolar.isEmpty
                ? Column(
                    children: [
                      Text(
                        "Hiç düello yok",
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  )
                : Container(
                    height: MediaQuery.of(context).size.height * 2 / 4,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Flexible(
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: duellolar.length,
                            itemBuilder: (context, index) {
                              var mavcutDuello = duellolar[index];
                              return GestureDetector(
                                onTap: () {
                                  Navigator.pop(context);
                                  Navigator.of(context).push(MaterialPageRoute(
                                    builder: (context) => DuelloPage(
                                      kelimeler: kelimeler,
                                      takimId:
                                          _takimDuelloProvider.mevcutTakim.id!,
                                      duelloId: mavcutDuello.id,
                                      kendiId:
                                          _takimDuelloProvider.userModel!.id!,
                                      name: _takimDuelloProvider
                                              .userModel!.name ??
                                          "isimsiz",
                                    ),
                                  ));
                                },
                                child: Card(
                                  elevation: 4,
                                  shadowColor: Colors.purple.withOpacity(0.3),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: LinearGradient(
                                              colors: [
                                                Colors.deepPurple,
                                                Colors.blueAccent
                                              ],
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.sports_kabaddi,
                                            size: 24,
                                            color: Colors.white,
                                          ),
                                        ),
                                        SizedBox(width: 12),
                                        Text(
                                          mavcutDuello.duelloAdi,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
          }

          return Dialog(
            insetPadding: EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Başlık
                  Text(
                    "⚔️ Düellolar",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      foreground: Paint()
                        ..shader = LinearGradient(
                          colors: [Colors.deepPurple, Colors.blueAccent],
                        ).createShader(Rect.fromLTWH(0, 0, 200, 70)),
                    ),
                  ),
                  const SizedBox(height: 16),

                  widget,

                  SizedBox(height: 12),
                  _gradientButton(
                    onTap: () {
                      Navigator.pop(context);
                      showDialog(
                        context: context,
                        builder: (context) {
                          final TextEditingController duelloAdiController =
                              TextEditingController();
                          final TextEditingController soruSayisiController =
                              TextEditingController();
                          bool isButtonEnabled() {
                            final adi = duelloAdiController.text.trim();
                            final sayi =
                                int.tryParse(soruSayisiController.text.trim());
                            return adi.isNotEmpty && sayi != null && sayi > 0;
                          }

                          return StatefulBuilder(
                            builder: (context, setState) {
                              return Dialog(
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20)),
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Başlık
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 12, horizontal: 16),
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [
                                              Colors.deepPurple,
                                              Colors.blueAccent
                                            ],
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: const Text(
                                          "Yeni Düello Oluştur",
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      const SizedBox(height: 16),

                                      // Düello Adı
                                      TextField(
                                        controller: duelloAdiController,
                                        decoration: InputDecoration(
                                          labelText: "Düello Adı",
                                          prefixIcon: const Icon(Icons.edit),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                        onChanged: (_) => setState(() {}),
                                      ),
                                      const SizedBox(height: 12),

                                      // Soru Sayısı
                                      TextField(
                                        controller: soruSayisiController,
                                        keyboardType: TextInputType.number,
                                        decoration: InputDecoration(
                                          labelText: "Soru Sayısı",
                                          prefixIcon: const Icon(
                                              Icons.format_list_numbered),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                        onChanged: (_) => setState(() {}),
                                      ),
                                      const SizedBox(height: 20),

                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context),
                                            child: const Text("İptal",
                                                style: TextStyle(
                                                    color: Colors.indigo)),
                                          ),
                                          const SizedBox(width: 12),
                                          Container(
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              gradient: LinearGradient(
                                                colors: isButtonEnabled()
                                                    ? [
                                                        Colors.deepPurple,
                                                        Colors.blueAccent
                                                      ]
                                                    : [
                                                        Colors.grey.shade200,
                                                        Colors.grey.shade200
                                                      ],
                                              ),
                                            ),
                                            child: ElevatedButton(
                                                onPressed: isButtonEnabled()
                                                    ? () async {
                                                        try {
                                                          final duelloAdi =
                                                              duelloAdiController
                                                                  .text
                                                                  .trim();
                                                          final soruSayisi =
                                                              int.parse(
                                                                  soruSayisiController
                                                                      .text
                                                                      .trim());

                                                          await _takimDuelloProvider
                                                              .createDuello(
                                                            Duello(
                                                              cevapGoster:
                                                                  false,
                                                              soruCevaplayanlar:
                                                                  0,
                                                              duelloBasladimi:
                                                                  false,
                                                              duelloLiderId:
                                                                  _takimDuelloProvider
                                                                      .userModel!
                                                                      .id,
                                                              streamCevaplar: {},
                                                              id: "",
                                                              soruIndexi: 0,
                                                              duelloAdi:
                                                                  duelloAdi,
                                                              soruSayisi:
                                                                  soruSayisi,
                                                              katilacakYarismacilarId: [],
                                                              hazirYarismacilarId: [],
                                                            ),
                                                            _takimDuelloProvider
                                                                .mevcutTakim
                                                                .id!,
                                                          );
                                                        } finally {
                                                          Navigator.pop(
                                                              context);
                                                        }
                                                      }
                                                    : null,
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: Colors
                                                      .transparent, // önemli!
                                                  shadowColor: Colors
                                                      .transparent, // gölgeyi kaldırır
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                  ),
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 20,
                                                      vertical: 12),
                                                ),
                                                child: Text(
                                                  "Oluştur",
                                                  style: TextStyle(
                                                      color: Colors.white),
                                                )),
                                          ),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                    icon: Icons.add,
                    text: "Düello Oluştur",
                  ),
                ],
              ),
            ),
          );
        });
  }
}
