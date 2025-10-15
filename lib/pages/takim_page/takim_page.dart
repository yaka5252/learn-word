import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:learn_word/model/kelime.dart';
import 'package:learn_word/model/user_model.dart';
import 'package:learn_word/pages/loading_overlay.dart';
import 'package:learn_word/pages/takim_page/view_provider/takim_page_ai_provider.dart';
import 'package:learn_word/pages/takim_page/view_provider/takim_page_duello_provider.dart';
import 'package:learn_word/pages/takim_page/view_provider/takim_page_kelime_provider.dart'
    hide ViewState;
import 'package:learn_word/pages/takim_page/view_provider/takim_page_provider.dart'
    hide ViewState;
import 'package:learn_word/pages/takim_page/widget/kelime_tile.dart';
import 'package:learn_word/pages/takim_page/widget/takim_page_duello_page.dart';
import 'package:learn_word/pages/takim_page/widget/takim_page_fab.dart';
import 'package:learn_word/pages/takim_page/widget/takim_settings_button.dart';

import 'package:learn_word/widget/takim_widgets/icon_button.dart';
import 'dart:math';

import 'package:provider/provider.dart';

// ignore: must_be_immutable
class TakimPage extends StatefulWidget {
  TakimPage({
    super.key,
  });

  @override
  State<TakimPage> createState() => _TakimPageState();
}

class _TakimPageState extends State<TakimPage>
    with SingleTickerProviderStateMixin {
  List<UserModel> kullanicilar = [];

  List<Kelime> kelimeler = [];

  Map<int, Map<int, List<Kelime>>> containerKelimeleri = {};
  Map<int, Map<int, Map<String, bool>>> containerGorunurMap = {};
  Map<int, bool> containerExpanded = {};

  TabController? _tabController;
  late TakimPageKelimeProvider takimKelimeProvider;
  late TakimPageProvider _takimProvider;
  int selectedTab = 0;

  @override
  void initState() {
    super.initState();

    _takimProvider = Provider.of<TakimPageProvider>(context, listen: false);

    Future.microtask(() async {
      await _takimProvider.algoritma();
      containerKelimeleri = _takimProvider.containerKelimeleri;
      kullanicilar = _takimProvider.kullanicilar;
      kelimeler = _takimProvider.kelimeler;
      containerGorunurMap = _takimProvider.containerGorunurMap;
      containerExpanded = _takimProvider.containerExpanded;

      _tabController = TabController(length: kullanicilar.length, vsync: this);

      _tabController!.addListener(() {
        setState(() {
          // Tab değiştiğinde rebuild edilsin
          selectedTab = _tabController!.index;
        });
      });
      setState(() {});
    });
  }

// State içinde ekleyeceğimiz yeni değişkenler

  bool mainEngVisibility = true;
  bool mainTrVisibility = true;
  bool mainExpanded = true;
  List<Kelime> siraKelimeleri = [];
  @override
  Widget build(BuildContext context) {
    takimKelimeProvider =
        Provider.of<TakimPageKelimeProvider>(context, listen: true);
    if (_tabController == null) {
      return Scaffold(
        body: Center(
            child: LoadingOverlay(
          message: "Kelimeler Yükleniyor",
        )),
      );
    }
    return DefaultTabController(
      length: kullanicilar.length,
      child: Scaffold(
        floatingActionButton: TakimPageFab(),
        extendBodyBehindAppBar: true,
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverAppBar(
                backgroundColor: Colors.white,
                pinned: true,
                floating: true,
                snap: false,
                elevation: 0,
                centerTitle: true,
                title: GestureDetector(
                    onLongPressStart: (details) {
                      Clipboard.setData(
                          ClipboardData(text: _takimProvider.mevcutTakim.id!));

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
                                "            ID kopyalandı! \n ${_takimProvider.mevcutTakim.id} ",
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
                    child: Text(
                      _takimProvider.mevcutTakim.takimName,
                      style: TextStyle(
                        fontSize: 30, // Büyük yazı
                        fontWeight: FontWeight.w200, // İnce harfler
                        color: Color.fromARGB(255, 85, 94, 62), // Siyah renk
                        // Harf aralığını biraz açabiliriz zarif görünmesi için
                        fontStyle: FontStyle.normal, // Düz yazı, italik değil
                      ),
                      textAlign: TextAlign.center, // Ortalanmış
                    )),
                actions: [
                  TakimSettingsButton(),
                ],
                bottom: TabBar(
                  controller: _tabController,
                  tabs: kullanicilar
                      .map((u) => Tab(text: u.name ?? "isimsiz"))
                      .toList(),
                  indicatorColor: Color.fromARGB(255, 105, 115, 79),
                  labelColor: Color.fromARGB(255, 105, 115, 79),
                  unselectedLabelColor: Colors.black38,
                ),
              )
            ];
          },
          body: TabBarView(
            physics: const NeverScrollableScrollPhysics(),
            children: kullanicilar.map((kullanici) {
              _takimProvider = Provider.of(context, listen: true);

              final kullaniciContainerKelimeleri =
                  containerKelimeleri[selectedTab] ?? {};
              final kullaniciContainerGorunurMap =
                  containerGorunurMap[selectedTab] ?? {};

              final siralar = kullaniciContainerKelimeleri.keys.toList()
                ..sort();

              return Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color.fromARGB(255, 255, 255, 216),
                      Color.fromARGB(255, 255, 225, 216)
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
                child: kullaniciContainerKelimeleri.isEmpty
                    ? Center(child: Text("Kelime bulunmuyor"))
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                // border: Border.all(
                                //     color: const Color
                                //         .fromARGB(
                                //         255, 138, 142, 129),
                                //     width: 2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  // Düello ikon
                                  GradientIconButton(
                                    icon: Icons.sports,
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.deepPurple,
                                        Colors.blueAccent
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    onPressed: () {
                                      final parentContext = context;
                                      showDialog(
                                        context: parentContext,
                                        builder: (parentContext) =>
                                            ChangeNotifierProvider(
                                          create: (context) =>
                                              TakimPageDuelloProvider(
                                                  _takimProvider.mevcutTakim),
                                          child: TakimPageDuelloPage(
                                            kelimeler: _takimProvider.kelimeler,
                                          ),
                                        ),
                                      );
                                    },
                                  ),

                                  const SizedBox(width: 8),
                                  // ENG visibility toggle
                                  GradientIconButton(
                                    icon: mainEngVisibility
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.blueAccent,
                                        const Color.fromARGB(
                                            255, 163, 110, 254),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        mainEngVisibility = !mainEngVisibility;
                                        kullaniciContainerGorunurMap
                                            .forEach((key, value) {
                                          value["eng"] = mainEngVisibility;
                                        });
                                      });
                                    },
                                  ),

                                  const SizedBox(width: 8),

                                  // TR visibility toggle
                                  GradientIconButton(
                                    icon: mainTrVisibility
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    gradient: LinearGradient(
                                      colors: [
                                        const Color.fromARGB(
                                            255, 163, 110, 254),
                                        const Color.fromARGB(
                                            255, 109, 161, 250),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        mainTrVisibility = !mainTrVisibility;
                                        kullaniciContainerGorunurMap
                                            .forEach((key, value) {
                                          value["tr"] = mainTrVisibility;
                                        });
                                      });
                                    },
                                  ),

                                  const SizedBox(width: 8),

                                  // Expand toggle
                                  GradientIconButton(
                                    icon: mainExpanded
                                        ? Icons.expand_less
                                        : Icons.expand_more,
                                    gradient: LinearGradient(
                                      colors: [
                                        const Color.fromARGB(
                                            255, 109, 161, 250),
//                            Color.fromARGB(255, 255, 135, 126),
                                        Color.fromARGB(255, 235, 126, 251)

                                        // const Color.fromARGB(255, 189, 154, 251),
                                        //       const Color.fromARGB(255, 109, 161, 253)
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        mainExpanded = !mainExpanded;
                                        containerExpanded.forEach((key, value) {
                                          containerExpanded[key] = mainExpanded;
                                        });
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              children: siralar.map((sira) {
                                siraKelimeleri =
                                    kullaniciContainerKelimeleri[sira]!;

                                return Container(
                                  padding: const EdgeInsets.all(2),
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Colors.white,
                                          Colors.white,
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Colors.black26,
                                          blurRadius: 6,
                                          offset: Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Header: Sıra + ikonlar
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Sıra $sira',
                                              style: const TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                            Row(
                                              children: [
                                                // ENG visibility toggle
                                                IconButton(
                                                  icon: Icon(
                                                    kullaniciContainerGorunurMap[
                                                            sira]!['eng']!
                                                        ? Icons.visibility
                                                        : Icons.visibility_off,
                                                  ),
                                                  onPressed: () {
                                                    setState(() {
                                                      kullaniciContainerGorunurMap[
                                                              sira]!['eng'] =
                                                          !kullaniciContainerGorunurMap[
                                                              sira]!['eng']!;
                                                    });
                                                  },
                                                ),
                                                // TR visibility toggle
                                                IconButton(
                                                  icon: Icon(
                                                    kullaniciContainerGorunurMap[
                                                            sira]!['tr']!
                                                        ? Icons.visibility
                                                        : Icons.visibility_off,
                                                  ),
                                                  onPressed: () {
                                                    setState(() {
                                                      kullaniciContainerGorunurMap[
                                                              sira]!['tr'] =
                                                          !kullaniciContainerGorunurMap[
                                                              sira]!['tr']!;
                                                    });
                                                  },
                                                ),
                                                // Shuffle
                                                IconButton(
                                                  icon:
                                                      const Icon(Icons.shuffle),
                                                  onPressed: () {
                                                    setState(() {
                                                      kullaniciContainerKelimeleri[
                                                              sira]!
                                                          .shuffle(Random());
                                                    });
                                                  },
                                                ),
                                                IconButton(
                                                  icon: Icon(
                                                    containerExpanded[sira]!
                                                        ? Icons.expand_less
                                                        : Icons.expand_more,
                                                  ),
                                                  onPressed: () {
                                                    setState(() {
                                                      containerExpanded[sira] =
                                                          !containerExpanded[
                                                              sira]!;
                                                    });
                                                  },
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Column(
                                          children:
                                              siraKelimeleri.map((kelime) {
                                            return !containerExpanded[sira]!
                                                ? SizedBox.shrink()
                                                : Consumer<
                                                    TakimPageKelimeProvider>(
                                                    builder: (context, provider,
                                                        child) {
                                                      return ChangeNotifierProvider(
                                                        create: (context) =>
                                                            TakimPageAiProvider(),
                                                        child: KelimeTile(
                                                          kullaniciContainerGorunurMap:
                                                              kullaniciContainerGorunurMap,
                                                          selectedTab:
                                                              selectedTab,
                                                          kelime: kelime,
                                                          sira: sira,
                                                        ),
                                                      );
                                                    },
                                                  );
                                          }).toList(),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  /// Şık Gradient Buton
}
