import 'package:flutter/material.dart';
import 'package:learn_word/locator/locator.dart';
import 'package:learn_word/model/user_model.dart';
import 'package:learn_word/view_model/user_provider.dart';

enum ViewState { Idle, Busy }

class ProfilPageProvider extends ChangeNotifier {
  ViewState deger = ViewState.Idle;

  UserProvider _userProvider = locator<UserProvider>();

  set state(ViewState value) {
    deger = value;
    notifyListeners();
  }

  Future<void> updateUser(UserModel userModel) async {
    _userProvider.updateUser(userModel);
  }
}
