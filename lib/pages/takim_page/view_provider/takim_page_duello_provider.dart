import 'package:flutter/material.dart';
import 'package:learn_word/locator/locator.dart';
import 'package:learn_word/model/duello.dart';
import 'package:learn_word/model/takim.dart';
import 'package:learn_word/model/user_model.dart';
import 'package:learn_word/services/firestore_duello_services.dart';
import 'package:learn_word/view_model/user_provider.dart';

enum ViewState { Idle, Busy }

class TakimPageDuelloProvider extends ChangeNotifier {
  ViewState deger = ViewState.Idle;
  UserProvider _userProvider = locator<UserProvider>();
  UserModel? get userModel => _userProvider.userModel;
  Takim mevcutTakim;

  TakimPageDuelloProvider(this.mevcutTakim);

  FirestoreDuelloServices _firestoreDuelloServices =
      locator<FirestoreDuelloServices>();

  set state(ViewState value) {
    deger = value;
    notifyListeners();
  }

  Future<void> createDuello(Duello duello, String takimId) {
    return _firestoreDuelloServices.createDuello(duello, takimId);
  }

  Future<List<Duello>> getAllDuello(String takimId) async {
    return await _firestoreDuelloServices.getAllDuello(takimId);
  }
}
