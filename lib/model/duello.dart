class Duello {
  bool duelloBasladimi;
  String? duelloLiderId;
  String id;
  int soruCevaplayanlar;
  bool cevapGoster;
  int soruIndexi;
  String duelloAdi;
  int soruSayisi;
  List<String> katilacakYarismacilarId;
  List<String> hazirYarismacilarId;
  Map<String, dynamic> streamCevaplar;

  Duello({
    required this.duelloBasladimi,
    this.duelloLiderId,
    required this.id,
    required this.soruCevaplayanlar,
    required this.cevapGoster,
    required this.soruIndexi,
    required this.duelloAdi,
    required this.soruSayisi,
    required this.katilacakYarismacilarId,
    required this.hazirYarismacilarId,
    required this.streamCevaplar,
  });

  Map<String, dynamic> toMap() {
    return {
      "duelloBasladimi": duelloBasladimi,
      "duelloLiderId": duelloLiderId,
      "id": id,
      "soruCevaplayanlar": soruCevaplayanlar,
      "cevapGoster": cevapGoster,
      "soruIndexi": soruIndexi,
      "duelloAdi": duelloAdi,
      "soruSayisi": soruSayisi,
      "katilacakYarismacilarId": katilacakYarismacilarId,
      "hazirYarismacilarId": hazirYarismacilarId,
      "streamCevaplar": streamCevaplar,
    };
  }

  factory Duello.fromMap(Map<String, dynamic> map) {
    return Duello(
      duelloBasladimi: map["duelloBasladimi"] ?? false,
      duelloLiderId: map["duelloLiderId"],
      id: map["id"] ?? "",
      soruCevaplayanlar: map["soruCevaplayanlar"] ?? 0,
      cevapGoster: map["cevapGoster"] ?? false,
      soruIndexi: map["soruIndexi"] ?? 0,
      duelloAdi: map["duelloAdi"] ?? "",
      soruSayisi: map["soruSayisi"] ?? 0,
      katilacakYarismacilarId: List<String>.from(map['katilacakYarismacilarId'] ?? []),
      hazirYarismacilarId: List<String>.from(map['hazirYarismacilarId'] ?? []),
      streamCevaplar: Map<String, dynamic>.from(map['streamCevaplar'] ?? {}),
    );
  }

  @override
  String toString() {
    return 'Duello(index: $soruIndexi, duelloAdi: $duelloAdi, soruSayisi: $soruSayisi, katilacakYarismacilarId: $katilacakYarismacilarId, hazirYarismacilarId: $hazirYarismacilarId)';
  }
}
