import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:learn_word/model/takim.dart';
import 'package:learn_word/model/user_model.dart';

class FirestoreTakimServices {
  final FirebaseFirestore _firebaseStore = FirebaseFirestore.instance;

  Future<void> takimOlustur(Takim takim, String uyeId) async {
    takim.id = _firebaseStore.collection("takimlar").doc().id;

    _firebaseStore
        .collection("takimlar")
        .doc("${takim.id}")
        .collection("takimUyeleri")
        .doc(uyeId)
        .set(
            {"uyeId": uyeId, "limit": 10, "mevcutLimit": 0, "kelimeSirasi": 1});

    _firebaseStore.collection("takimlar").doc("${takim.id}").set(takim.toMap());
  }

  Future<bool> takimaKatil(String takimId, String eklenecekMemberId) async {
    final docRef = _firebaseStore.collection("takimlar").doc(takimId);

    try {
      var deger = await _firebaseStore.runTransaction((transaction) async {
        final snapshot = await transaction.get(docRef);

        if (!snapshot.exists) {
          // Takım bulunamazsa hata fırlat.
          throw Exception("Takım bulunamadı");
        }

        final List takimUyeSayisi = snapshot.get("takimUyeleriId");

        if (takimUyeSayisi.length < 6) {
          _firebaseStore
              .collection("takimlar")
              .doc(takimId)
              .collection("takimUyeleri")
              .doc(eklenecekMemberId)
              .set({
            "uyeId": eklenecekMemberId,
            "limit": 10,
            "mevcutLimit": 0,
            "kelimeSirasi": 1
          });

          await _firebaseStore.collection("takimlar").doc(takimId).update({
            "takimUyeleriId": FieldValue.arrayUnion([eklenecekMemberId])
          });
          return true;
        }
        return false;
      });
      return deger;
    } catch (e) {
      // Herhangi bir hata durumunda `false` döndür.
      print("Takıma katılırken bir hata oluştu: $e");
      return false;
    }
  }

  Future<void> takimdanCik(String takimId, String kendiId) async {
    _firebaseStore
        .collection("takimlar")
        .doc("${takimId}")
        .collection("takimUyeleri")
        .doc(kendiId)
        .delete();

    await _firebaseStore.collection("takimlar").doc(takimId).update({
      "takimUyeleriId": FieldValue.arrayRemove([kendiId])
    });
  }

  Future<List<Takim>> getAllMemberTakim(String userId) async {
    debugPrint("}+*****************");

    QuerySnapshot querySnapshot = await _firebaseStore
        .collection("takimlar")
        .where("takimUyeleriId", arrayContains: userId)
        .get();

    var data = querySnapshot.docs
        .map(
          (e) => Takim.fromMap(e.data() as Map<String, dynamic>),
        )
        .toList();
    debugPrint("}+**7777777777777777777777777777** ${data}");
    return data;
    //[Takim(tumKelimeler: [], id: "111", takimUyeleriId: [], takimName: "nwet")];
  }

  Future<List<UserModel>> getAllMemberUser(List<String> takimUyeleriId) async {
    var data = await _firebaseStore
        .collection("users")
        .where(FieldPath.documentId, whereIn: takimUyeleriId)
        .get();
    return data.docs
        .map(
          (e) => UserModel.fromMap(e.data()),
        )
        .toList();
  }
}
