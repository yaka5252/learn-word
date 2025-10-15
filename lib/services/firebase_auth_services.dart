import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:learn_word/model/user_model.dart';

class FirebaseAuthServices {
  FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  UserModel? _userFromFirebase(User? user) {
    // ignore: unnecessary_null_comparison
    if (user == null) return null;

    return UserModel(
      name: null,
      mail: user.email!,
      id: user.uid,
    );
  }

  Future<UserModel?> getUserData() async {
    try {
      User? _user = await _firebaseAuth.currentUser;

      return _userFromFirebase(_user);
    } catch (e) {
      throw Exception("currentUser hata : $e");
    }
  }

  Future<bool> signOut() async {
    try {
      final googleSginIn = GoogleSignIn();
      await googleSginIn.signOut();
      await _firebaseAuth.signOut();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<UserModel?> signInWithGoogle() async {
    GoogleSignIn _googleSignIn = GoogleSignIn();
    GoogleSignInAccount? _googleUser = await _googleSignIn.signIn();

    if (_googleUser != null) {
      GoogleSignInAuthentication _googleAuth = await _googleUser.authentication;

      if (_googleAuth.accessToken != null && _googleAuth.idToken != null) {
        UserCredential sonuc = await _firebaseAuth.signInWithCredential(
            GoogleAuthProvider.credential(
                idToken: _googleAuth.idToken,
                accessToken: _googleAuth.accessToken));
        return _userFromFirebase(sonuc.user);
      } else {
        return null;
      }
    } else {
      return null;
    }
  }
}
