import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:learn_word/model/duello.dart';
import 'package:learn_word/model/kelime.dart';
import 'package:learn_word/model/soru.dart';
import 'package:learn_word/view_model/view_model.dart';
import 'package:provider/provider.dart';

class DuelloPage extends StatefulWidget {
  final List<Kelime> kelimeler;
  final String takimId;
  final String duelloId;
  final String kendiId;
  final String name;

  DuelloPage({
    super.key,
    required this.kelimeler,
    required this.takimId,
    required this.duelloId,
    required this.kendiId,
    required this.name,
  });

  @override
  State<DuelloPage> createState() => _DuelloPageState();
}

class _DuelloPageState extends State<DuelloPage> {
  late ViewModel viewModel;
  List<Soru>? sorular;
  Map<int, String> localCevaplar = {}; // local cevapları saklıyoruz

  @override
  void initState() {
    super.initState();
    viewModel = Provider.of<ViewModel>(context, listen: false);

    // Kullanıcıyı düelloya ekle
    viewModel.joinDuello(
        widget.duelloId, widget.kendiId, widget.takimId, widget.name);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        elevation: 4,
        backgroundColor: Color.fromARGB(255, 178, 150, 255),
        centerTitle: true,
        title: const Text(
          "Düello",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection("takimlar")
              .doc(widget.takimId)
              .collection("duellolar")
              .doc(widget.duelloId)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Center(child: CircularProgressIndicator());
            }

            final duello =
                Duello.fromMap(snapshot.data!.data() as Map<String, dynamic>);

            if (duello.soruSayisi > widget.kelimeler.length) {
              viewModel.updateDuello(duello.id, widget.takimId,
                  {"soruSayisi": widget.kelimeler.length});
            }

            // Soruları bir kez al
            if (duello.duelloBasladimi && sorular == null) {
              viewModel
                  .getAllSoru(widget.duelloId, widget.takimId)
                  .then((value) {
                setState(() {
                  sorular = value;
                });
              });
            }

            if (duello.duelloBasladimi && sorular == null) {
              return const Center(child: CircularProgressIndicator());
            }

            // Lider ise soruları ilerlet
            if (duello.soruCevaplayanlar == duello.hazirYarismacilarId.length &&
                duello.duelloLiderId == widget.kendiId &&
                duello.duelloBasladimi &&
                !duello.cevapGoster) {
              WidgetsBinding.instance.addPostFrameCallback((_) async {
                await viewModel.changeCevapGosterAndSoruIndex(
                    duello.id, widget.takimId, duello.hazirYarismacilarId);
              });
            }

            return _buildDuelloUI(duello);
          },
        ),
      ),
    );
  }

  Widget _buildDuelloUI(Duello duello) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildYarismacilarKartlari(duello),
          const SizedBox(height: 20),
          if (!duello.duelloBasladimi)
            _buildBaslangicEkrani(duello)
          else
            _buildSoruEkrani(duello),
        ],
      ),
    );
  }

  Widget _buildYarismacilarKartlari(Duello duello) {
    if (duello.duelloBasladimi) {
      // duello.streamCevaplar["p0HPQKZaBjRzDJkmlZ5aIVe4Y2q11"] = {
      //   "name": "Anonim",
      //   "skor": 0,
      //   "cevap": ""
      // };
      final entries = duello.streamCevaplar.entries.toList();

      // 2’şer 2’şer böl
      List<List<MapEntry<String, dynamic>>> rowChunks = [];
      for (var i = 0; i < entries.length; i += 2) {
        rowChunks.add(entries.sublist(
            i, i + 2 > entries.length ? entries.length : i + 2));
      }

      return Column(
        children: rowChunks.map((chunk) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: chunk.map((entry) {
              final Map<String, dynamic> data =
                  Map<String, dynamic>.from(entry.value);
              final name = data["name"] ?? "Anonim";
              final skor = data["skor"] ?? 0;

              // Kart rengini belirle
              Gradient? gradient;
              if (duello.cevapGoster) {
                bool? cevapDogruMu = true;
                if (data["cevap"] == null) {
                  cevapDogruMu = null;
                } else if (data["cevap"] !=
                    sorular![duello.soruIndexi].dogruCevap) {
                  cevapDogruMu = false;
                }
                if (cevapDogruMu == true) {
                  gradient = const LinearGradient(
                    colors: [
                      Colors.greenAccent,
                      Colors.green,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  );
                } else if (cevapDogruMu == false) {
                  gradient = const LinearGradient(
                    colors: [Colors.redAccent, Colors.red],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  );
                }
              }

              return Expanded(
                child: Container(
                  margin: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: gradient ??
                        (data["cevap"] == null
                            ? const LinearGradient(
                                colors: [
                                  Color.fromARGB(255, 149, 188, 255),
                                  Color.fromARGB(255, 178, 150, 255),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : const LinearGradient(
                                colors: [
                                  Colors.blueAccent,
                                  Colors.deepPurpleAccent,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 6,
                        offset: Offset(0, 4),
                      )
                    ],
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.symmetric(
                        horizontal: MediaQuery.of(context).size.width * 0.01,
                        vertical: 2),
                    leading: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Text(
                        name[0].toUpperCase(),
                        style: const TextStyle(
                            color: Colors.black, fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Container(
                      alignment: Alignment.center,
                      height: MediaQuery.of(context).size.height * 0.04,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          name + "",
                          style: TextStyle(
                              fontSize:
                                  MediaQuery.of(context).size.width * 0.05,
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: SkorText(
                        skor: skor,
                        importantParam: duello.cevapGoster,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        }).toList(),
      );
    }
    return Column(
      children: duello.streamCevaplar.entries.map((entry) {
        final Map<String, dynamic> data =
            Map<String, dynamic>.from(entry.value);
        final name = data["name"] ?? "Anonim";

        final skor = data["skor"] ?? 0;

        //final importantParam = duello.cevapGoster;

        // Kart rengini belirle
        Gradient? gradient;
        if (duello.cevapGoster) {
          bool? cevapDogruMu = true;
          if (data["cevap"] == null) {
            cevapDogruMu = null;
          } else if (data["cevap"] != sorular![duello.soruIndexi].dogruCevap) {
            cevapDogruMu = false;
          }
          if (cevapDogruMu == true) {
            gradient = const LinearGradient(
              colors: [
                Colors.green,
                Colors.greenAccent,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            );
          } else if (cevapDogruMu == false) {
            gradient = const LinearGradient(
              colors: [Colors.redAccent, Colors.red],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            );
          }
          // cevapDogruMu null ise gradient null kalacak, yani orijinal gradient kullanılacak
        }

        return Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: gradient ??
                (data["cevap"] == null
                    ? LinearGradient(
                        colors: [
                          Color.fromARGB(255, 178, 150, 255),
                          Color.fromARGB(255, 149, 188, 255)
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : LinearGradient(
                        colors: [Colors.deepPurpleAccent, Colors.blueAccent],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 6,
                offset: Offset(0, 4),
              )
            ],
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                name[0].toUpperCase(),
                style: const TextStyle(
                    color: Colors.black, fontWeight: FontWeight.bold),
              ),
            ),
            title: Text(
              name,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
            ),
            trailing: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: SkorText(
                    skor: skor,
                    importantParam: duello.cevapGoster,
                  ),
                )),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBaslangicEkrani(Duello duello) {
    final hazir = duello.hazirYarismacilarId.length;

    return Center(
      child: Card(
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        color: Colors.white, // Kart beyaz
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Hazır: $hazir / ${duello.katilacakYarismacilarId.length}",
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple),
              ),
              const SizedBox(height: 16),
              Text(
                "Soru Sayısı: ${duello.soruSayisi}",
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87),
              ),
              const SizedBox(height: 32),
              if (duello.duelloLiderId == widget.kendiId)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      var yeniSorular =
                          soruOlustur(widget.kelimeler, duello.soruSayisi);
                      await viewModel.soruKaydet(
                          widget.duelloId, widget.takimId, yeniSorular);
                      setState(() {
                        sorular = yeniSorular;
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          vertical: 0, horizontal: 0), // Ink ile ayarlanacak
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      elevation: 8,
                      backgroundColor: Colors.transparent, // gradient için
                      shadowColor: Colors.transparent,
                    ),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color.fromARGB(255, 178, 150, 255),
                            Color.fromARGB(255, 149, 188, 255)
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        constraints: const BoxConstraints(
                            minHeight: 50), // Buton yüksekliği
                        child: const Text(
                          "Düelloyu Başlat",
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                )
              else
                Text(
                  "Liderin başlatması bekleniyor...",
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSoruEkrani(Duello duello) {
    if (duello.soruIndexi >= (duello.soruSayisi)) {
      return const Center(
          child: Text("Düello Bitti!", style: TextStyle(fontSize: 22)));
    }

    final aktifSoru = sorular![duello.soruIndexi];

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      transitionBuilder: (child, animation) {
        final offsetAnimation =
            Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                .animate(animation);
        return SlideTransition(position: offsetAnimation, child: child);
      },
      child: Column(
        key: ValueKey(aktifSoru.sira),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.grey.shade100,
                border: Border.all(
                    color: const Color.fromARGB(255, 176, 188, 255), width: 3)),
            margin: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            child: Padding(
                padding: const EdgeInsets.all(14),
                child: SizedBox(
                  height: 100, // widget yüksekliğini belirle
                  child: Stack(
                    children: [
                      // Soru metni ortada
                      Center(
                        child: Text(
                          aktifSoru.soru,
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.normal,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      // Soru numarası sol üstte
                      Positioned(
                        top: 0,
                        left: 0,
                        child: Text(
                          "Soru ${aktifSoru.sira}",
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
          ),
          const SizedBox(height: 24),
          ...aktifSoru.siklar.map((secim) {
            final dogru = secim == aktifSoru.dogruCevap;

            final kendiCevap = localCevaplar[aktifSoru.sira];

            Color? renk;
            if (duello.cevapGoster && kendiCevap != null) {
              if (secim == kendiCevap) {
                renk = dogru ? Colors.green : Colors.red;
              } else if (dogru) {
                renk = Colors.green;
              }
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: (renk == null)
                    ? const LinearGradient(
                        colors: [Colors.deepPurpleAccent, Colors.blueAccent],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: renk,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: kendiCevap != null
                      ? null
                      : () async {
                          final dogruMu = secim == aktifSoru.dogruCevap;

                          // Local kaydet
                          setState(() {
                            localCevaplar[aktifSoru.sira] = secim;
                          });

                          // Backend'e kaydet
                          await viewModel.soruCevapla(secim, duello.id,
                              widget.takimId, widget.kendiId, dogruMu);
                        },
                  child: Center(
                    child: Text(
                      secim,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  List<Soru> soruOlustur(List<Kelime> kelimeler, int soruSayisi) {
    final random = Random();
    final sorular = <Soru>[];
    kelimeler.shuffle(random);
    final secilenler = kelimeler.take(soruSayisi).toList();

    for (int i = 0; i < secilenler.length; i++) {
      final dogruKelime = secilenler[i];
      final yanlislar = kelimeler.where((k) => k.id != dogruKelime.id).toList()
        ..shuffle(random);
      final secilenYanlislar = yanlislar.take(3).map((k) => k.eng).toList();
      final siklar = [dogruKelime.eng, ...secilenYanlislar];
      siklar.shuffle(random);

      sorular.add(Soru(
          sira: i + 1,
          soru: dogruKelime.tr,
          siklar: siklar,
          dogruCevap: dogruKelime.eng));
    }
    return sorular;
  }
}

class SkorText extends StatefulWidget {
  final int skor;
  final bool importantParam;
  const SkorText({required this.skor, required this.importantParam, Key? key})
      : super(key: key);

  @override
  State<SkorText> createState() => _SkorTextState();
}

class _SkorTextState extends State<SkorText> {
  late int currentSkor;

  @override
  void initState() {
    super.initState();
    currentSkor = widget.skor;
  }

  @override
  void didUpdateWidget(covariant SkorText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.importantParam != widget.importantParam) {
      setState(() {
        currentSkor = widget.skor;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      currentSkor.toString(),
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
    );
  }
}
