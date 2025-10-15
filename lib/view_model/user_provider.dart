import 'package:flutter/material.dart';
import 'package:learn_word/locator/locator.dart';
import 'package:learn_word/model/user_model.dart';
import 'package:learn_word/services/firebase_auth_services.dart';
import 'package:learn_word/services/firebase_database.dart';
import 'package:learn_word/services/firestore_user_services.dart';

enum ViewState { Idle, Busy }

class UserProvider extends ChangeNotifier {
  FirebaseAuthServices _firebaseAuthServices = locator<FirebaseAuthServices>();
  FirestoreUserServices _firestoreUserServices =
      locator<FirestoreUserServices>();
  FirebaseDatabase _firebaseDatabase = locator<FirebaseDatabase>();

  ViewState signInDeger = ViewState.Idle;
  UserModel? userModel;

  set state(ViewState value) {
    signInDeger = value;
    notifyListeners();
  }

  UserProvider() {
    currentUser();
    //  getAllMusteri();
  }

  Future<UserModel?> currentUser() async {
    try {
      state = ViewState.Busy;
      UserModel? _user = await _firebaseAuthServices.getUserData();
      UserModel? okunanUser;
      if (_user != null) {
        okunanUser = await _firestoreUserServices.readUser(_user.id!);
      }
      userModel = okunanUser;
      state = ViewState.Idle;
      return okunanUser;
    } catch (e) {
      return null;
    } finally {
      state = ViewState.Idle;
    }
  }

  Future<UserModel?> signInWithGoogle() async {
    try {
      state = ViewState.Busy;
      UserModel? _user = await _firebaseAuthServices.signInWithGoogle();
      if (_user != null) {
        await _firebaseDatabase.saveUser(_user);

        userModel = await _firebaseDatabase.readUser(_user.id!);
        debugPrint(
            "0000000000000000000000000  ${userModel}}+111111111111111111");

        return userModel;
      }
      return null;
    } catch (e) {
      throw Exception(e.toString() + "777");
    } finally {
      state = ViewState.Idle;
    }
  }

  Future<bool> signOut() async {
    state = ViewState.Busy;
    bool foo = await _firebaseAuthServices.signOut();

    userModel = null;
    state = ViewState.Idle;
    return foo;
  }

  updateUser(UserModel user) async {
    await _firestoreUserServices.updateUser(user);
  }
}
