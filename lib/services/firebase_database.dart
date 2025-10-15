import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:learn_word/model/duello.dart';
import 'package:learn_word/model/kelime.dart';
import 'package:learn_word/model/soru.dart';
import 'package:learn_word/model/takim.dart';
import 'package:learn_word/model/user_model.dart';

class FirebaseDatabase {
  final FirebaseFirestore _firebaseStore = FirebaseFirestore.instance;

  saveUser(UserModel user) async {
    // QuerySnapshot query = await _firebaseStore
    //     .collection("users")
    //     .where("email", isEqualTo: user.mail)
    //     .get();
    // if (query.docs.isEmpty) {
    await _firebaseStore
        .collection("users")
        .doc(user.id!)
        .set(user.toMap(), SetOptions(merge: false));

    return true;
    // } else {
    //   return false;
    // }
  }

  Future<UserModel?> readUser(String id) async {
    DocumentSnapshot _okunanUser = await _firebaseStore.doc("users/$id").get();

    Map<String, dynamic> okunanUserBilgileriMap =
        _okunanUser.data() as Map<String, dynamic>;

    UserModel? _okunanUserBilgileriNesnesi =
        UserModel.fromMap(okunanUserBilgileriMap);

    return _okunanUserBilgileriNesnesi;
  }

  updateUser(UserModel user) async {
    await _firebaseStore.collection("users").doc(user.id!).update(
          user.toMap(),
        );
  }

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

//----------------------

  Future<List<Duello>> getAllDuello(String takimId) async {
    var que = await _firebaseStore
        .collection("takimlar")
        .doc(takimId)
        .collection("duellolar")
        .where("duelloBasladimi", isEqualTo: false)
        .get();
    return que.docs
        .map(
          (e) => Duello.fromMap(e.data()),
        )
        .toList();
  }

  Future<void> createDuello(Duello duello, String takimId) async {
    duello.id = _firebaseStore.collection("takimlar").doc().id;
    var que = await _firebaseStore
        .collection("takimlar")
        .doc(takimId)
        .collection("kelimeler")
        .get();
    if (duello.soruSayisi > que.docs.length) {
      duello.soruSayisi = que.docs.length;
    }
    await _firebaseStore
        .collection("takimlar")
        .doc(takimId)
        .collection("duellolar")
        .doc(duello.id)
        .set(duello.toMap());
  }

  Future<void> joinDuello(
      String duelloId, String katilimciId, String takimId, String name) async {
//  await   _firebaseStore
//         .collection("takimlar")
//         .doc(takimId)
//         .collection("duellolar")
//         .doc(duelloId)
//         .collection("yarismacialr")
//         .doc(katilimciId)
//         .set({
//       "katilimciName": name,
//       "katilimciId": katilimciId,
//       "dogru": 0,
//       "yanlis": 0,
//       "bos": 0
//     });

    final docRef = FirebaseFirestore.instance
        .collection("takimlar")
        .doc(takimId)
        .collection("duellolar")
        .doc(duelloId);

    final snapshot = await docRef.get();
    final data = snapshot.data() as Map<String, dynamic>;

    final streamCevaplar =
        (data["streamCevaplar"] ?? {}) as Map<String, dynamic>;

    if (!streamCevaplar.containsKey(katilimciId)) {
      await docRef.update({
        "streamCevaplar.$katilimciId": {"name": name},
        "hazirYarismacilarId": FieldValue.arrayUnion([katilimciId])
      });
    }
  }

  Stream<Duello> streamDuello(String takimId, String duelloId) {
    return _firebaseStore
        .collection("takimlar")
        .doc(takimId)
        .collection("duellolar")
        .doc(duelloId)
        .snapshots()
        .map((doc) => Duello.fromMap(doc.data()!));
  }

  Future<Duello> getDuello(Duello duello, String takimId) async {
    var que = await _firebaseStore
        .collection("takimlar")
        .doc(takimId)
        .collection("duellolar")
        .doc(duello.id)
        .get();
    return Duello.fromMap(que.data()!);
  }

  Future<List<Soru>> getAllSoru(String duelloId, String takimId) async {
    QuerySnapshot<Map<String, dynamic>> que = await _firebaseStore
        .collection("takimlar")
        .doc(takimId)
        .collection("duellolar")
        .doc(duelloId)
        .collection("sorular")
        .orderBy("sira", descending: false)
        .get();

    return que.docs
        .map(
          (e) => Soru.fromMap(e.data()),
        )
        .toList();
  }

  Future<void> soruCevapla(String cevap, String duelloId, String takimId,
      String kendiId, bool? cevapDogrumu) async {
    final duelloRef = await _firebaseStore
        .collection("takimlar")
        .doc(takimId)
        .collection("duellolar")
        .doc(duelloId);
    //     if (cevapDogrumu == true) {
    //   await _firebaseStore
    //       .collection("takimlar")
    //       .doc(takimId)
    //       .collection("duellolar")
    //       .doc(duelloId)
    //       .update({
    //     "dogru": FieldValue.increment(1),
    //   });
    // } else if (cevapDogrumu == false) {
    //   await _firebaseStore
    //       .collection("takimlar")
    //       .doc(takimId)
    //       .collection("duellolar")
    //       .doc(duelloId)
    //       .update({"yanlis": FieldValue.increment(1)});
    // } else {
    //   await _firebaseStore
    //       .collection("takimlar")
    //       .doc(takimId)
    //       .collection("duellolar")
    //       .doc(duelloId)
    //       .update({"bos": FieldValue.increment(1)});
    // }

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(duelloRef);

      // streamCevaplar artık Map<String, dynamic>
      Map<String, dynamic> streamCevaplar =
          Map<String, dynamic>.from(snapshot['streamCevaplar'] ?? {});

      // kendiId için map oluştur veya var olanı al
      Map<String, dynamic> kendiMap =
          Map<String, dynamic>.from(streamCevaplar[kendiId] ?? {});

      // cevap ve skor güncelle
      kendiMap["soruCevaplandimi"] = true;
      kendiMap["cevap"] = cevap;
      kendiMap["skor"] = (kendiMap["skor"] ?? 0) +
          (cevapDogrumu == true
              ? 5
              : cevapDogrumu == false
                  ? -1
                  : 0);

      // streamCevaplar içine geri ekle
      streamCevaplar[kendiId] = kendiMap;

      // Firestore transaction ile güncelle
      transaction.update(duelloRef, {
        "soruCevaplayanlar": FieldValue.increment(1),
        "streamCevaplar": streamCevaplar,
      });
    });
  }

  Future<void> updateDuello(
      String duelloId, String takimId, Map<String, dynamic> map) async {
  await  _firebaseStore
        .collection("takimlar")
        .doc(takimId)
        .collection("duellolar")
        .doc(duelloId)
        .update(map);
  }

  Future<void> soruKaydet(
      String duelloId, String takimId, List<Soru> sorular) async {
    WriteBatch batch = FirebaseFirestore.instance.batch();
    var ref = await _firebaseStore
        .collection("takimlar")
        .doc(takimId)
        .collection("duellolar")
        .doc(duelloId)
        .collection("sorular");

    for (var soru in sorular) {
      var newDoc = ref.doc();
      batch.set(newDoc, soru.toMap());
    }

    await batch.commit();

    await _firebaseStore
        .collection("takimlar")
        .doc(takimId)
        .collection("duellolar")
        .doc(duelloId)
        .update({"duelloBasladimi": true});
  }

  Future<void> changeCevapGosterAndSoruIndex(
      String duelloId, String takimId, List<String> yarismacilarId) async {
    await _firebaseStore
        .collection("takimlar")
        .doc(takimId)
        .collection("duellolar")
        .doc(duelloId)
        .update({"cevapGoster": true});

    await Future.delayed(Duration(seconds: 5));
    final Map<String, dynamic> updates = {};
    for (var i in yarismacilarId) {
      updates["streamCevaplar.$i.soruCevaplandimi"] = null;
      updates["streamCevaplar.$i.cevap"] = null;
    }

// ekstra alanları aynı map'e ekle
    updates.addAll({
      "cevapGoster": false,
      "soruIndexi": FieldValue.increment(1),
      "soruCevaplayanlar": 0,
    });

    await _firebaseStore
        .collection("takimlar")
        .doc(takimId)
        .collection("duellolar")
        .doc(duelloId)
        .update(updates);
  }
}
