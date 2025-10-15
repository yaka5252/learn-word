import 'package:flutter/material.dart';
import 'package:learn_word/locator/locator.dart';
import 'package:learn_word/model/kelime.dart';
import 'package:learn_word/model/takim.dart';
import 'package:learn_word/model/user_model.dart';
import 'package:learn_word/pages/takim_page/view_provider/takim_page_kelime_provider.dart';
import 'package:learn_word/services/firestore_takim_services.dart';
import 'package:learn_word/view_model/user_provider.dart';

enum ViewState { Idle, Busy }

class TakimPageProvider extends ChangeNotifier {
  ViewState deger = ViewState.Idle;
  Takim mevcutTakim;
  UserProvider _userProvider = locator<UserProvider>();

  UserModel? get userModel => _userProvider.userModel;
  FirestoreTakimServices _firestoreTakimServices = FirestoreTakimServices();
  List<UserModel> kullanicilar = [];

  List<Kelime> kelimeler = [];

  Map<int, Map<int, List<Kelime>>> containerKelimeleri = {};
  Map<int, Map<int, Map<String, bool>>> containerGorunurMap = {};
  Map<int, bool> containerExpanded = {};

  TakimPageProvider(this.mevcutTakim);

  late TakimPageKelimeProvider _takimKelimeProvider =
      TakimPageKelimeProvider(mevcutTakim);

  set state(ViewState value) {
    deger = value;
    notifyListeners();
  }

  Future<List<UserModel>> getAllMemberUser(List<String> takimUyeleriId) async {
    return _firestoreTakimServices.getAllMemberUser(takimUyeleriId);
  }

  Future<void> takimdanCik(String takimId) async {
    //  AnaSayfaProvider _anaSayfaProvider = locator<AnaSayfaProvider>();

    await _firestoreTakimServices.takimdanCik(
        takimId, _userProvider.userModel!.id!);
    // _anaSayfaProvider.takimlar.removeWhere((takim) => takim.id == takimId);
    // _anaSayfaProvider.notifyListeners();
  }

  Future<void> algoritma() async {
    kullanicilar = await getAllMemberUser(mevcutTakim.takimUyeleriId);

    UserModel? benimKullanicim = kullanicilar
        .where(
          (kullanici) => kullanici.id == userModel!.id!,
        )
        .toList()[0];

    kullanicilar.remove(benimKullanicim);

    kullanicilar.insert(0, benimKullanicim);

    debugPrint(
        kullanicilar.toString() + "------++++++++--------------------------");

    kelimeler = await _takimKelimeProvider.getAllKelime(mevcutTakim.id!);
    debugPrint(kelimeler.toString() + "---------------------------------");

    for (var kullanici in kullanicilar) {
      final kullaniciKelimeleri =
          kelimeler.where((kelime) => kelime.sahibiId == kullanici.id).toList();

      final siralar = kullaniciKelimeleri.map((k) => k.sira).toSet();

      containerKelimeleri[kullanicilar.indexOf(kullanici)] = {};
      containerGorunurMap[kullanicilar.indexOf(kullanici)] = {};

      for (var sira in siralar) {
        containerExpanded[sira!] ??= true; // default açık

        containerKelimeleri[kullanicilar.indexOf(kullanici)]![sira] =
            kullaniciKelimeleri.where((k) => k.sira == sira).toList();
        containerGorunurMap[kullanicilar.indexOf(kullanici)]![sira] = {
          'eng': true,
          'tr': true
        };
      }
    }
  }
}
