import 'package:flutter/material.dart';
import 'package:learn_word/locator/locator.dart';
import 'package:learn_word/services/yapay_zeka_services.dart';

enum ViewState { Idle, Busy }

class TakimPageAiProvider extends ChangeNotifier {
  YapayZekaServices _yapayZekaServices = locator<YapayZekaServices>();
  ViewState deger = ViewState.Idle;

  set state(ViewState value) {
    deger = value;
    notifyListeners();
  }

  Future<String> createCumle(String word) async {
    state = ViewState.Busy;
    var data = await _yapayZekaServices.createCumle(word);
    state = ViewState.Idle;
    return data;
  }
}
