
// ignore_for_file: public_member_api_docs, sort_constructors_first
class Soru {
  int sira;
  String soru;
  List<String> siklar;
  String dogruCevap;
  Soru({
    required this.sira,
    required this.soru,
    required this.siklar,
    required this.dogruCevap,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      "sira":sira,
      'soru': soru,
      'siklar': siklar,
      'dogruCevap': dogruCevap,
    };
  }

  factory Soru.fromMap(Map<String, dynamic> map) {
    return Soru(
      sira:map["sira"],
      soru: map['soru'] as String,
      siklar: (map['siklar'] as List<dynamic>).map((e) => e as String,).toList(),
      dogruCevap: map['dogruCevap'] as String,
    );
  }

  @override
  String toString() =>
      'Soru(soru: $soru, siklar: $siklar, dogruCevap: $dogruCevap)';
}
