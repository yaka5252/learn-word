import 'package:flutter/foundation.dart';
import 'package:learn_word/locator/locator.dart';
import 'package:learn_word/model/duello.dart';
import 'package:learn_word/model/kelime.dart';
import 'package:learn_word/model/soru.dart';
import 'package:learn_word/model/takim.dart';
import 'package:learn_word/model/user_model.dart';
import 'package:learn_word/repository/repository.dart';

enum ViewState { Idle, Busy }

class ViewModel with ChangeNotifier {
  ViewState loadingDeger = ViewState.Idle;
  ViewState signInDeger = ViewState.Idle;
  Repository _repository = locator<Repository>();
  UserModel? userModel;

  set state(ViewState value) {
    signInDeger = value;
    notifyListeners();
  }

  set loadingState(ViewState value) {
    loadingDeger = value;
    notifyListeners();
  }

  ViewModel() {
    currentUser();
    //  getAllMusteri();
  }

  Future<UserModel?> currentUser() async {
    try {
      state = ViewState.Busy;

      userModel = await _repository.getUserData();
      return userModel;
    } finally {
      state = ViewState.Idle;
    }
  }

  Future<UserModel?> signInWithGoogle() async {
    try {
      state = ViewState.Busy;
      userModel = await _repository.signInWithGoogle();
      return userModel;
    } catch (e) {
      throw Exception("Vew Model sigInAnonumusliy HATASI $e");
    } finally {
      state = ViewState.Idle;
    }
  }

  updateUser(UserModel user) async {
    await _repository.updateUser(user);
  }

  Future<bool> signOut() async {
    state = ViewState.Busy;
    bool foo = await _repository.signOut();

    userModel = null;
    state = ViewState.Idle;
    return foo;
  }

  Future<void> takimOlustur(Takim takim) async {
    _repository.takimOlustur(takim, userModel!.id!);
  }

  Future<bool> takimaKatil(String takimId, String eklenecekMemberId) async {
    return await _repository.takimaKatil(takimId, eklenecekMemberId);
  }

  Future<void> takimdanCik(String takimId) async {
    return _repository.takimdanCik(takimId, userModel!.id!);
  }

  Future<List<Takim>> getAllMemberTakim() async {
    loadingState = ViewState.Busy;

    var data = await _repository.getAllMemberTakim(userModel!.id!);
    loadingState = ViewState.Idle;

    debugPrint("}+***666666666666666666**");
    return data;
  }

  Future<Kelime?> kelimeEkle(Kelime kelime, String takimId) async {
    return await _repository.kelimeEkle(kelime, takimId);
  }

  Future<void> kelimeDuzenle(Kelime guncelKelime, String takimId) async {
    await _repository.kelimeDuzenle(guncelKelime, takimId);
  }

  Future<void> kelimeSil(String silinecekKelimeId, String takimId) async {
    await _repository.kelimeSil(silinecekKelimeId, takimId);
  }

  Future<List<Kelime>> getAllKelime(String takimId) async {
    loadingState = ViewState.Busy;

    var data = await _repository.getAllKelime(takimId);
    loadingState = ViewState.Idle;

    return data;
  }

  Future<List<UserModel>> getAllMemberUser(List<String> takimUyeleriId) async {
    return _repository.getAllMemberUser(takimUyeleriId);
  }

  Future<void> createDuello(Duello duello, String takimId) {
    return _repository.createDuello(duello, takimId);
  }

  Future<List<Duello>> getAllDuello(String takimId) async {
    return await _repository.getAllDuello(takimId);
  }

  Future<void> joinDuello(
      String duelloId, String katilimciId, String takimId, String name) async {
    return await _repository.joinDuello(duelloId, katilimciId, takimId, name);
  }

  Future<List<Soru>> getAllSoru(String duelloId, String takimId) async {
    return await _repository.getAllSoru(duelloId, takimId);
  }

  Future<void> soruCevapla(String cevap, String duelloId, String takimId,
      String kendiId, bool? cevapDogrumu) {
    return _repository.soruCevapla(
        cevap, duelloId, takimId, kendiId, cevapDogrumu);
  }

  Future<void> soruKaydet(String duelloId, String takimId, List<Soru> sorular) {
    return _repository.soruKaydet(duelloId, takimId, sorular);
  }

  Future<void> changeCevapGosterAndSoruIndex(
      String duelloId, String takimId, List<String> yarismacilarId) {
    return _repository.changeCevapGosterAndSoruIndex(
        duelloId, takimId, yarismacilarId);
  }

  Stream<Duello> streamDuello(String takimId, String duelloId) {
    return _repository.streamDuello(takimId, duelloId);
  }

  Future<void> updateDuello(
      String duelloId, String takimId, Map<String, dynamic> map) async {
    await _repository.updateDuello(duelloId, takimId, map);
  }
}
