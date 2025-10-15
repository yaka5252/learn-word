import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:learn_word/model/duello.dart';
import 'package:learn_word/model/soru.dart';

class FirestoreDuelloServices {
  final FirebaseFirestore _firebaseStore = FirebaseFirestore.instance;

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
    await _firebaseStore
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

    await Future.delayed(Duration(seconds: 2));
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
