import 'package:flutter/material.dart';
import 'package:learn_word/model/takim.dart';
import 'package:learn_word/pages/ana_sayfa/widgets/dialog_button.dart';
import 'package:learn_word/widget/buttons/modernFAB.dart';
import 'package:provider/provider.dart';
import 'package:learn_word/pages/ana_sayfa/view_provider/ana_sayfa_provider.dart';

// ignore: must_be_immutable
class AnaSayfaFla extends StatelessWidget {
  AnaSayfaFla({super.key});
  bool durum = false;

  @override
  Widget build(BuildContext context) {
    AnaSayfaProvider _anaSayfaProvider =
        Provider.of<AnaSayfaProvider>(context, listen: false);

    void _showCreateTeamDialog(BuildContext context) {
      final TextEditingController _controller = TextEditingController();

      showDialog(
        context: context,
        builder: (context) => Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Yeni Takım Oluştur',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    labelText: 'Takım Adı',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    DialogButton(
                        text: 'İptal',
                        textColor: Colors.black54,
                        bg1Color: Colors.grey[200]!,
                        bg2Color: Colors.grey[200]!,
                        onPressed: () => Navigator.pop(context)),
                    DialogButton(
                        text: 'Oluştur',
                        textColor: Colors.white,
                        bg1Color: Colors.blueAccent,
                        bg2Color: Colors.purpleAccent,
                        onPressed: () async {
                          if (durum) {
                          } else {
                            try {
                              durum = true;
                              await _anaSayfaProvider.takimOlustur(Takim(
                                  takimName: _controller.text,
                                  takimUyeleriId: [
                                    _anaSayfaProvider.userModel!.id!
                                  ],
                                  id: null));
                              await _anaSayfaProvider.getAllMemberTakim();

                              // Backend kaydetme işlemi
                            } finally {
                              Navigator.pop(context);
                            }
                          }
                        }),
                  ],
                )
              ],
            ),
          ),
        ),
      );
    }

    bool? _showJoinTeamDialog(BuildContext context) {
      final TextEditingController _controller = TextEditingController();
      bool? deger = true;
      showDialog(
        context: context,
        builder: (context) => Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Takıma Katıl',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    labelText: 'Takım ID',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    DialogButton(
                        text: 'İptal',
                        textColor: Colors.black54,
                        bg1Color: Colors.grey[200]!,
                        bg2Color: Colors.grey[200]!,
                        onPressed: () => Navigator.pop(context)),
                    DialogButton(
                        text: 'Katıl',
                        textColor: Colors.white,
                        bg1Color: Colors.blueAccent,
                        bg2Color: Colors.purpleAccent,
                        onPressed: () async {
                          if (durum) {
                          } else {
                            try {
                              durum = true;

                              deger = await _anaSayfaProvider.takimaKatil(
                                  _controller.text,
                                  _anaSayfaProvider.userModel!.id!);
                              await _anaSayfaProvider.getAllMemberTakim();

                              // Backend katılma işlemi
                            } finally {
                              Navigator.pop(context);
                            }
                          }
                        }),
                  ],
                )
              ],
            ),
          ),
        ),
      );
      return deger;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            modernFAB(
                label: 'Takıma Katıl',
                icon: Icons.group_add,
                colors: [
                  Colors.purpleAccent,
                  Colors.deepPurple,
                ],
                onPressed: () async {
                  bool? deger = await _showJoinTeamDialog(context);

                  if (deger == false) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Takım dolu veya Yanlış ID"),
                        backgroundColor: Colors.deepPurple,
                      ),
                    );
                  }
                }),
            const SizedBox(height: 12),
            modernFAB(
              label: 'Takım Oluştur',
              icon: Icons.add,
              colors: [Colors.deepPurple, Colors.purpleAccent],
              onPressed: () => _showCreateTeamDialog(context),
            ),
            const SizedBox(height: 75),
          ],
        ),
      ],
    );
  }
}
