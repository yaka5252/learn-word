import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:learn_word/model/kelime.dart';

class FirestoreKelimeServices {
  final FirebaseFirestore _firebaseStore = FirebaseFirestore.instance;

  Future<Kelime?> kelimeEkle(Kelime kelime, String takimId) async {
    kelime.id = _firebaseStore.collection("takimlar").doc().id;

    final docRef = _firebaseStore
        .collection("takimlar")
        .doc(takimId)
        .collection("takimUyeleri")
        .doc(kelime.sahibiId);

    var sonuc = await _firebaseStore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);

      if (!snapshot.exists) {
        throw Exception("ÜYE bulunamadı");
      }

      final mevcutLimit = snapshot.get("mevcutLimit");
      final limit = snapshot.get("limit");
      final kelimeSirasi = snapshot.get("kelimeSirasi");
      if (mevcutLimit + 1 <= limit) {
        kelime.sira = kelimeSirasi;
        // +1 ekle
        transaction.update(docRef, {
          "mevcutLimit": FieldValue.increment(1),
        });
      } else {
        kelime.sira = kelimeSirasi + 1;
        // +1 ekle
        transaction.update(docRef, {
          "kelimeSirasi": FieldValue.increment(1),
          "mevcutLimit": 0,
        });
        // throw Exception("Limit dolmuş, yeni üye eklenemez!");
      }

      transaction.set(
        _firebaseStore
            .collection("takimlar")
            .doc(takimId)
            .collection("kelimeler")
            .doc(kelime.id),
        kelime.toMap(),
      );
      return kelime;
    });
    return sonuc;
  }

  Future<void> kelimeDuzenle(Kelime guncelKelime, String takimId) async {
    await _firebaseStore
        .collection("takimlar")
        .doc(takimId)
        .collection("kelimeler")
        .doc(guncelKelime.id)
        .update(
          guncelKelime.toMap(),
        );
  }

  Future<void> kelimeSil(String silinecekKelimeId, String takimId) async {
    await _firebaseStore
        .collection("takimlar")
        .doc(takimId)
        .collection("kelimeler")
        .doc(silinecekKelimeId)
        .delete();
  }

  Future<List<Kelime>> getAllKelime(String takimId) async {
    QuerySnapshot querySnapshot = await _firebaseStore
        .collection("takimlar")
        .doc(takimId)
        .collection("kelimeler")
        .get();

    var data = querySnapshot.docs
        .map(
          (e) => Kelime.fromMap(e.data() as Map<String, dynamic>),
        )
        .toList();

    return data;
    //[Takim(tumKelimeler: [], id: "111", takimUyeleriId: [], takimName: "nwet")];
  }
}
