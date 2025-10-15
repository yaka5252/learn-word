import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class YapayZekaServices {
  final String _apiKey = "${dotenv.env['GEMINI_API_KEY']}";
  Future<String> createCumle(String word) async {
    late String _result;
    GenerativeModel _model = GenerativeModel(
      model: 'gemini-2.5-flash', // Hızlı ve uygun maliyetli model
      apiKey: _apiKey,
    );

    final prompt =
        "Kelime: '$word'. Bu İngilizce kelimeyi kullanarak İngilizce tek bir basit cümle kur. Sadece cümleyi ve başka hiçbir şey döndürme.";

    try {
      // API isteği gönderme (SDK ile daha kolay)
      final response = await _model.generateContent([Content.text(prompt)]);

      // Sonucu güncelleme
      // Gelen metni temizleyip sonucu atıyoruz.
      _result = response.text?.trim() ?? "Cümle oluşturulamadı.";
    } catch (e) {
      // Hata yakalama
      debugPrint("Gemini API Hatası: $e");
      _result = "Hata oluştu: API isteği başarısız oldu. Konsolu kontrol edin.";
    } finally {
      // Yükleme durumunu kapat
      debugPrint("Gemini API Sonucu: $_result");
      return _result;
    }
  }
}
