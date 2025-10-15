import 'dart:convert';


// ignore_for_file: public_member_api_docs, sort_constructors_first
class Takim {
  String? id;
  
  List<String> takimUyeleriId;
  String takimName;
  Takim({
    required this.id,
    required this.takimUyeleriId,
    required this.takimName,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      "id": id,
      'takimUyeleriId': takimUyeleriId,
      'takimName': takimName,
    };
  }

  factory Takim.fromMap(Map<String, dynamic> map) {
    return Takim(
      id: map["id"],
      takimUyeleriId: List<String>.from(map["takimUyeleriId"] ?? []),
      takimName: map['takimName'] as String,
    );
  }

  String toJson() => json.encode(toMap());

  factory Takim.fromJson(String source) =>
      Takim.fromMap(json.decode(source) as Map<String, dynamic>);
}
