import 'package:flutter/material.dart';
import 'package:learn_word/locator/locator.dart';
import 'package:learn_word/model/kelime.dart';
import 'package:learn_word/model/takim.dart';
import 'package:learn_word/model/user_model.dart';

import 'package:learn_word/services/firestore_kelime_services.dart';
import 'package:learn_word/services/yapay_zeka_services.dart';
import 'package:learn_word/view_model/user_provider.dart';

enum ViewState { Idle, Busy }

class TakimPageKelimeProvider extends ChangeNotifier {
  ViewState deger = ViewState.Idle;

  UserProvider _userProvider = locator<UserProvider>();
  UserModel? get userModel => _userProvider.userModel;
  YapayZekaServices _yapayZekaServices = YapayZekaServices();
  FirestoreKelimeServices _firestoreKelimeServices =
      locator<FirestoreKelimeServices>();
  Takim mevcutTakim;

  TakimPageKelimeProvider(this.mevcutTakim);

  set state(ViewState value) {
    deger = value;
    notifyListeners();
  }

  Future<Kelime?> kelimeEkle(Kelime kelime, String takimId) async {
    state = ViewState.Busy;
    var data = await _firestoreKelimeServices.kelimeEkle(kelime, takimId);
    state = ViewState.Idle;
    return data;
  }

  Future<void> kelimeDuzenle(Kelime guncelKelime, String takimId) async {
    state = ViewState.Busy;
    await _firestoreKelimeServices.kelimeDuzenle(guncelKelime, takimId);
    state = ViewState.Idle;
  }

  Future<void> kelimeSil(String silinecekKelimeId, String takimId) async {
    state = ViewState.Busy;
    await _firestoreKelimeServices.kelimeSil(silinecekKelimeId, takimId);
    state = ViewState.Idle;
  }

  Future<List<Kelime>> getAllKelime(String takimId) async {
    state = ViewState.Busy;

    var data = await _firestoreKelimeServices.getAllKelime(takimId);
    state = ViewState.Idle;

    return data;
  }

  Future<String> createCumle(String word) async {
    state = ViewState.Busy;
    var data = await _yapayZekaServices.createCumle(word);
    state = ViewState.Idle;
    return data;
  }
}
