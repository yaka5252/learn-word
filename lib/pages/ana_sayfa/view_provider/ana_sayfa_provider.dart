import 'package:flutter/material.dart';
import 'package:learn_word/locator/locator.dart';
import 'package:learn_word/model/takim.dart';
import 'package:learn_word/model/user_model.dart';
import 'package:learn_word/services/firestore_takim_services.dart';
import 'package:learn_word/view_model/user_provider.dart';

enum ViewState { Idle, Busy }

class AnaSayfaProvider extends ChangeNotifier {
  ViewState deger = ViewState.Busy;

  FirestoreTakimServices _firestoreTakimServices =
      locator<FirestoreTakimServices>();
  UserProvider _userProvider = locator<UserProvider>();
  UserModel? get userModel => _userProvider.userModel;
  List<Takim> takimlar = [];

  AnaSayfaProvider() {
    getAllMemberTakim();
  }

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

  Future<List<Takim>> getAllMemberTakim() async {
    try {
      state = ViewState.Busy;

      var data =
          await _firestoreTakimServices.getAllMemberTakim(userModel!.id!);
      takimlar = data;

      debugPrint("}+***666666666666666666**");
      return data;
    } catch (e) {
      return [];
    } finally {
      state = ViewState.Idle;
    }
  }
}
