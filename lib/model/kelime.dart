// ignore_for_file: public_member_api_docs, sort_constructors_first

import 'package:cloud_firestore/cloud_firestore.dart';

class Kelime {
  String? id;
  String sahibiId;
  int? sira;
  String tr;
  String eng;
  Timestamp? eklenmeZamani;

  Kelime({
    required this.id,
    required this.sahibiId,
    required this.sira,
    required this.tr,
    required this.eng,
    this.eklenmeZamani,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      "id":id,
      "sahibiId": sahibiId,
      "sira": sira,
      'tr': tr,
      'eng': eng,
      'eklenmeZamani': eklenmeZamani ?? FieldValue.serverTimestamp(),
    };
  }

  factory Kelime.fromMap(Map<String, dynamic> map) {
    return Kelime(
      id: map["id"],
      sahibiId: map["sahibiId"],
      sira: map["sira"],
      tr: map['tr'] as String,
      eng: map['eng'] as String,
      eklenmeZamani: map['eklenmeZamani'],
    );
  }

  @override
  String toString() {
    return 'Kelime(id: $id, sahibiId: $sahibiId, sira: $sira, tr: $tr, eng: $eng, eklenmeZamani: $eklenmeZamani)';
  }
}
