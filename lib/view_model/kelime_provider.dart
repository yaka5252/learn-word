import 'package:flutter/material.dart';
import 'package:learn_word/locator/locator.dart';
import 'package:learn_word/model/kelime.dart';
import 'package:learn_word/services/firestore_kelime_services.dart';
import 'package:learn_word/view_model/view_model.dart';

class KelimeProvider extends ChangeNotifier {
  ViewState deger = ViewState.Idle;
  FirestoreKelimeServices _firestoreKelimeServices =
      locator<FirestoreKelimeServices>();

  set state(ViewState value) {
    deger = value;
    notifyListeners();
  }

  Future<Kelime?> kelimeEkle(Kelime kelime, String takimId) async {
    return await _firestoreKelimeServices.kelimeEkle(kelime, takimId);
  }

  Future<void> kelimeDuzenle(Kelime guncelKelime, String takimId) async {
    await _firestoreKelimeServices.kelimeDuzenle(guncelKelime, takimId);
  }

  Future<void> kelimeSil(String silinecekKelimeId, String takimId) async {
    await _firestoreKelimeServices.kelimeSil(silinecekKelimeId, takimId);
  }

  Future<List<Kelime>> getAllKelime(String takimId) async {
    deger = ViewState.Busy;

    var data = await _firestoreKelimeServices.getAllKelime(takimId);
    deger = ViewState.Idle;

    return data;
  }
}
