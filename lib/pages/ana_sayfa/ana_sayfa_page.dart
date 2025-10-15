import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:learn_word/model/takim.dart';
import 'package:learn_word/pages/ana_sayfa/view_provider/ana_sayfa_provider.dart';
import 'package:learn_word/pages/ana_sayfa/widgets/ana_sayfa_fla.dart';
import 'package:learn_word/pages/loading_overlay.dart';
import 'package:learn_word/pages/takim_page/takim_page.dart';
import 'package:learn_word/pages/takim_page/view_provider/takim_page_duello_provider.dart'
    hide ViewState;
import 'package:learn_word/pages/takim_page/view_provider/takim_page_kelime_provider.dart'
    hide ViewState;
import 'package:learn_word/pages/takim_page/view_provider/takim_page_provider.dart'
    hide ViewState;

import 'package:provider/provider.dart';

// Örnek takım modeli

class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key});

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  late AnaSayfaProvider _anaSayfaProvider;
  List<Takim> takimlar = [];
  @override
  void initState() {
    super.initState();
    debugPrint("}+111111111111111111");

    // _anaSayfaProvider = Provider.of<AnaSayfaProvider>(context, listen: false);

    // Future.microtask(() async {
    //   takimlar = await _anaSayfaProvider.getAllMemberTakim();
    // });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      //  isYeriIsmiOlustur();
    });
  }

  @override
  Widget build(BuildContext context) {
    _anaSayfaProvider = Provider.of<AnaSayfaProvider>(context, listen: true);

    if (_anaSayfaProvider.deger == ViewState.Busy) {
      return Scaffold(body: LoadingOverlay(message: "Takımlar Yükleniyor"));
    }
    return Container(
      child: Scaffold(
        backgroundColor: Colors.blueGrey.shade50, // Soft mavi arka plan
        appBar: AppBar(
          backgroundColor: Colors.indigo.shade700,
          elevation: 0,
          automaticallyImplyLeading: false,
          flexibleSpace: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blueAccent, Colors.purpleAccent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(Icons.waving_hand, color: Colors.white, size: 28),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Hoş geldin",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          Text(
                            _anaSayfaProvider.userModel?.name ?? "Kullanıcı",
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(
                            height: 3,
                          ),
                          Text(
                            "Takımına Basılı TUT",
                            style: TextStyle(
                              fontSize: 9,
                              color: Colors.white70,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          toolbarHeight: 110, // AppBar yüksekliğini kart için biraz artırıyoruz
        ),
        body: Selector<AnaSayfaProvider, int>(
            selector: (context, provider) => provider.takimlar.length,
            builder: (context, value, child) {
              return _anaSayfaProvider.takimlar.isEmpty
                  ? Padding(
                      padding: EdgeInsetsGeometry.fromLTRB(
                          0, MediaQuery.of(context).size.height / 3, 0, 0),
                      child: ShaderMask(
                        // ShaderMask, bir widget'ın (burada Text) üzerine bir gradyan uygulamak için kullanılır.
                        shaderCallback: (Rect bounds) {
                          // Burada mor ve mavi tonlarında bir LineerGradyan oluşturuyoruz.
                          // Başlangıç rengi mor, bitiş rengi mavi.
                          return const LinearGradient(
                            colors: [
                              Color(0xFF8A2BE2),
                              Color(0xFF4169E1)
                            ], // Mor ve Mavi tonları
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ).createShader(bounds);
                        },
                        child: const Text(
                          "Hiç takımın yok, hemen oluştur veya arkadaşlarınınkine katıl!",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors
                                .white, // Gradyanın görünmesi için metin rengi genellikle beyaz veya siyah yapılır.
                          ),
                        ),
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 5),
                      child: ListView.builder(
                        itemCount: _anaSayfaProvider.takimlar.length,
                        itemBuilder: (context, index) {
                          final takim = _anaSayfaProvider.takimlar[index];
                          return GestureDetector(
                            onLongPressStart: (details) {
                              Clipboard.setData(ClipboardData(text: takim.id!));

                              final overlay = Overlay.of(context);
                              OverlayEntry overlayEntry = OverlayEntry(
                                builder: (context) => Positioned(
                                  left: details.globalPosition.dx - 100,
                                  top: details.globalPosition.dy + 50,
                                  child: Material(
                                    color: Colors.transparent,
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 10),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Colors.blueAccent,
                                            Colors.purpleAccent
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black26,
                                            blurRadius: 8,
                                            offset: Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        "            ID kopyalandı! \n ${takim.id} ",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );

                              overlay.insert(overlayEntry);
                              Future.delayed(Duration(seconds: 2), () {
                                overlayEntry.remove();
                              });
                            },

                            // TODO: Takım sayfasına gitme
                            onTap: () async {
                              await Navigator.of(context)
                                  .push(MaterialPageRoute(
                                builder: (context) => MultiProvider(providers: [
                                  ChangeNotifierProvider.value(
                                      value:
                                          _anaSayfaProvider), // ✅ AnaSayfaProvider’ı geçir
                                  ChangeNotifierProvider(
                                      create: (context) =>
                                          TakimPageKelimeProvider(takim)),
                                  ChangeNotifierProvider(
                                      create: (context) =>
                                          TakimPageDuelloProvider(takim)),
                                  ChangeNotifierProvider(
                                      create: (context) =>
                                          TakimPageProvider(takim)),
                                ], child: TakimPage()),
                              ));
                            },
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 10),
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.indigo.shade400,
                                    Colors.blueAccent.shade200
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(25),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.blueGrey.withOpacity(0.3),
                                    blurRadius: 12,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        takim.takimName,
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          const Icon(Icons.group,
                                              color: Colors.white70, size: 18),
                                          const SizedBox(width: 6),
                                          Text(
                                            '${takim.takimUyeleriId.length} üye',
                                            style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const Icon(Icons.arrow_forward_ios,
                                      color: Colors.white70),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    );
            }),

        floatingActionButton: AnaSayfaFla(),
      ),
    );
  }
}
