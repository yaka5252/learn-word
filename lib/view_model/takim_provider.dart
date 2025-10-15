import 'package:flutter/material.dart';
import 'package:learn_word/locator/locator.dart';
import 'package:learn_word/model/takim.dart';
import 'package:learn_word/model/user_model.dart';
import 'package:learn_word/services/firestore_takim_services.dart';
import 'package:learn_word/view_model/user_provider.dart';

enum ViewState { Idle, Busy }

class TakimProvider extends ChangeNotifier {
  ViewState deger = ViewState.Idle;
  FirestoreTakimServices _firestoreTakimServices =
      locator<FirestoreTakimServices>();
  UserProvider _userProvider = locator<UserProvider>();
  UserModel? get userModel => _userProvider.userModel;

  set state(ViewState value) {
    deger = value;
    notifyListeners();
  }

  Future<void> takimOlustur(Takim takim) async {
    _firestoreTakimServices.takimOlustur(takim, _userProvider.userModel!.id!);
  }

  Future<bool> takimaKatil(String takimId, String eklenecekMemberId) async {
    return await _firestoreTakimServices.takimaKatil(
        takimId, eklenecekMemberId);
  }

  Future<void> takimdanCik(String takimId) async {
    return _firestoreTakimServices.takimdanCik(
        takimId, _userProvider.userModel!.id!);
  }

  Future<List<Takim>> getAllMemberTakim() async {
    deger = ViewState.Busy;

    var data = await _firestoreTakimServices
        .getAllMemberTakim(_userProvider.userModel!.id!);
    deger = ViewState.Idle;

    debugPrint("}+***666666666666666666**");
    return data;
  }

  Future<List<UserModel>> getAllMemberUser(List<String> takimUyeleriId) async {
    deger = ViewState.Busy;
    var data = await _firestoreTakimServices.getAllMemberUser(takimUyeleriId);
    deger = ViewState.Idle;
    return data;
  }
}
