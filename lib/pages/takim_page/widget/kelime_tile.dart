import 'package:flutter/material.dart';
import 'package:learn_word/model/kelime.dart';
import 'package:learn_word/pages/takim_page/view_provider/takim_page_ai_provider.dart';
import 'package:learn_word/pages/takim_page/widget/kelime_upgrate_button.dart';
import 'package:provider/provider.dart';

class KelimeTile extends StatefulWidget {
  const KelimeTile(
      {Key? key,
      required this.kelime,
      required this.sira,
      required this.kullaniciContainerGorunurMap,
      required this.selectedTab})
      : super(key: key);
  final Map kullaniciContainerGorunurMap;
  final int selectedTab;
  final Kelime kelime;
  final int sira;

  @override
  State<KelimeTile> createState() => _KelimeTileState();
}

class _KelimeTileState extends State<KelimeTile> {
  bool cumleContanir = false;
  var data = "data";
  @override
  Widget build(BuildContext context) {
    final TakimPageAiProvider _takimAiProvider =
        Provider.of<TakimPageAiProvider>(context);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color.fromARGB(255, 255, 225, 216),
            Color.fromARGB(255, 231, 222, 255),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 90,
                child: Text(
                  widget.kullaniciContainerGorunurMap[widget.sira]!['eng']!
                      ? widget.kelime.eng
                      : '••••',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    decoration: widget
                            .kullaniciContainerGorunurMap[widget.sira]!['eng']!
                        ? null
                        : TextDecoration.lineThrough,
                  ),
                ),
              ),

              KelimeUpgrateButton(
                  selectedTab: widget.selectedTab, kelime: widget.kelime),
              SizedBox(
                width: 2,
              ),

              // TODO: AI butonu
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Container(
                  width: 33,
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
                          !cumleContanir
                              ? Icons.assistant
                              : Icons.assistant_outlined,
                          color: Colors.white,
                          size: 18,
                        ),
                        onPressed: () async {
                          setState(() {
                            cumleContanir = cumleContanir ? false : true;
                          });
                          data = await _takimAiProvider
                              .createCumle(widget.kelime.eng);
                          setState(() {});
                        }),
                  ),
                ),
              ),

              Container(
                width: 100,
                //   color: Colors.amber,
                child: Text(
                  widget.kullaniciContainerGorunurMap[widget.sira]!['tr']!
                      ? widget.kelime.tr
                      : '••••',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    decoration:
                        widget.kullaniciContainerGorunurMap[widget.sira]!['tr']!
                            ? null
                            : TextDecoration.lineThrough,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),

              // --- Düzenleme ikonu
            ],
          ),
          cumleContanir
              ? _takimAiProvider.deger == ViewState.Busy
                  ? Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12)),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Center(
                                    child: SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                      color: Color.fromARGB(255, 198, 165, 255),
                                      strokeWidth: 2.5),
                                )),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12)),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Center(child: Text(data)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
              : SizedBox.shrink()
        ],
      ),
    );
  }
}
