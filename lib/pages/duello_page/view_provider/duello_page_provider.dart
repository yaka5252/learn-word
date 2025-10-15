import 'package:flutter/material.dart';
import 'package:learn_word/locator/locator.dart';
import 'package:learn_word/model/duello.dart';
import 'package:learn_word/model/soru.dart';
import 'package:learn_word/services/firestore_duello_services.dart';

enum ViewState { Idle, Busy }

class DuelloPageProvider extends ChangeNotifier {
  FirestoreDuelloServices _firestoreDuelloServices =
      locator<FirestoreDuelloServices>();
  ViewState deger = ViewState.Idle;

  set state(ViewState value) {
    deger = value;
    notifyListeners();
  }

  Future<void> joinDuello(
      String duelloId, String katilimciId, String takimId, String name) async {
    return await _firestoreDuelloServices.joinDuello(
        duelloId, katilimciId, takimId, name);
  }

  Future<List<Soru>> getAllSoru(String duelloId, String takimId) async {
    return await _firestoreDuelloServices.getAllSoru(duelloId, takimId);
  }

  Future<void> soruCevapla(String cevap, String duelloId, String takimId,
      String kendiId, bool? cevapDogrumu) {
    return _firestoreDuelloServices.soruCevapla(
        cevap, duelloId, takimId, kendiId, cevapDogrumu);
  }

  Future<void> soruKaydet(String duelloId, String takimId, List<Soru> sorular) {
    return _firestoreDuelloServices.soruKaydet(duelloId, takimId, sorular);
  }

  Future<void> changeCevapGosterAndSoruIndex(
      String duelloId, String takimId, List<String> yarismacilarId) {
    return _firestoreDuelloServices.changeCevapGosterAndSoruIndex(
        duelloId, takimId, yarismacilarId);
  }

  Stream<Duello> streamDuello(String takimId, String duelloId) {
    return _firestoreDuelloServices.streamDuello(takimId, duelloId);
  }

  Future<void> updateDuello(
      String duelloId, String takimId, Map<String, dynamic> map) async {
    await _firestoreDuelloServices.updateDuello(duelloId, takimId, map);
  }
}
