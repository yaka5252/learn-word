import 'package:learn_word/locator/locator.dart';
import 'package:learn_word/model/duello.dart';
import 'package:learn_word/model/kelime.dart';
import 'package:learn_word/model/soru.dart';
import 'package:learn_word/model/takim.dart';
import 'package:learn_word/model/user_model.dart';
import 'package:learn_word/services/firebase_auth_services.dart';
import 'package:learn_word/services/firebase_database.dart';

class Repository {
  final FirebaseAuthServices _firebaseAuthServices =
      locator<FirebaseAuthServices>();

  FirebaseDatabase _firebaseDatabase = locator<FirebaseDatabase>();

  Future<UserModel?> getUserData() async {
    try {
      UserModel? _user = await _firebaseAuthServices.getUserData();
      UserModel? okunanUser;
      if (_user != null) {
        okunanUser = await _firebaseDatabase.readUser(_user.id!);
      }

      return okunanUser;
    } catch (e) {
      return null;
    }
  }

  Future<UserModel?> signInWithGoogle() async {
    try {
      UserModel? _user = await _firebaseAuthServices.signInWithGoogle();
      if (_user != null) {
        await _firebaseDatabase.saveUser(_user);

        return await _firebaseDatabase.readUser(_user.id!);
      }
      return null;
    } catch (e) {
      throw Exception(e.toString() + "777");
    }
  }

  updateUser(UserModel user) async {
    await _firebaseDatabase.updateUser(user);
  }

  Future<bool> signOut() async {
    return await _firebaseAuthServices.signOut();
  }

  Future<void> takimOlustur(Takim takim, String uyeId) async {
    _firebaseDatabase.takimOlustur(takim, uyeId);
  }

  Future<bool> takimaKatil(String takimId, String eklenecekMemberId) async {
    return await _firebaseDatabase.takimaKatil(takimId, eklenecekMemberId);
  }

  Future<void> takimdanCik(String takimId, String kendiId) async {
    return _firebaseDatabase.takimdanCik(takimId, kendiId);
  }

  Future<List<Takim>> getAllMemberTakim(String userId) async {
    var data = await _firebaseDatabase.getAllMemberTakim(userId);
    print("}+*****88888888888888888* ${data.length}");
    return data;
  }

  Future<Kelime?> kelimeEkle(Kelime kelime, String takimId) async {
    return await _firebaseDatabase.kelimeEkle(kelime, takimId);
  }

  Future<void> kelimeDuzenle(Kelime guncelKelime, String takimId) async {
    await _firebaseDatabase.kelimeDuzenle(guncelKelime, takimId);
  }

  Future<void> kelimeSil(String silinecekKelimeId, String takimId) async {
    await _firebaseDatabase.kelimeSil(silinecekKelimeId, takimId);
  }

  Future<List<Kelime>> getAllKelime(String takimId) async {
    return _firebaseDatabase.getAllKelime(takimId);
  }

  Future<List<UserModel>> getAllMemberUser(List<String> takimUyeleriId) async {
    return _firebaseDatabase.getAllMemberUser(takimUyeleriId);
  }

  Future<void> createDuello(Duello duello, String takimId) {
    return _firebaseDatabase.createDuello(duello, takimId);
  }

  Future<List<Duello>> getAllDuello(String takimId) async {
    return _firebaseDatabase.getAllDuello(takimId);
  }

  Future<void> joinDuello(
      String duelloId, String katilimciId, String takimId, String name) {
    return _firebaseDatabase.joinDuello(duelloId, katilimciId, takimId, name);
  }

  Future<List<Soru>> getAllSoru(String duelloId, String takimId) {
    return _firebaseDatabase.getAllSoru(duelloId, takimId);
  }

  Future<void> soruCevapla(String cevap, String duelloId, String takimId,
      String kendiId, bool? cevapDogrumu) {
    return _firebaseDatabase.soruCevapla(
        cevap, duelloId, takimId, kendiId, cevapDogrumu);
  }

  Future<void> soruKaydet(String duelloId, String takimId, List<Soru> sorular) {
    return _firebaseDatabase.soruKaydet(duelloId, takimId, sorular);
  }

  Future<void> changeCevapGosterAndSoruIndex(
      String duelloId, String takimId, List<String> yarismacilarId) {
    return _firebaseDatabase.changeCevapGosterAndSoruIndex(
        duelloId, takimId, yarismacilarId);
  }

  Stream<Duello> streamDuello(String takimId, String duelloId) {
    return _firebaseDatabase.streamDuello(takimId, duelloId);
  }

  Future<void> updateDuello(
      String duelloId, String takimId, Map<String, dynamic> map) async {
    await _firebaseDatabase.updateDuello(duelloId, takimId, map);
  }
}
