import 'package:flutter/foundation.dart';
import 'package:learn_word/locator/locator.dart';
import 'package:learn_word/model/user_model.dart';
import 'package:learn_word/services/firebase_auth_services.dart';
import 'package:learn_word/services/firebase_database.dart';

enum ViewState { Idle, Busy }

class SignInPageProvider extends ChangeNotifier {
  ViewState deger = ViewState.Idle;
  FirebaseAuthServices _firebaseAuthService = FirebaseAuthServices();
  FirebaseDatabase _firebaseDatabase = locator<FirebaseDatabase>();
  set state(ViewState value) {
    deger = value;
    notifyListeners();
  }

  Future<UserModel?> signInWithGoogle() async {
    try {
      UserModel? _user = await _firebaseAuthService.signInWithGoogle();
      if (_user != null) {
        await _firebaseDatabase.saveUser(_user);

        return await _firebaseDatabase.readUser(_user.id!);
      }
      return null;
    } catch (e) {
      throw Exception(e.toString() + "777");
    }
  }
}
