import 'package:flutter/material.dart';

class Functions {
  topla(int a, int b) {
    return a + b;
  }

  carp(int a, int b) {
    return a * b;
  }

  bol(int a, int b) {
    return a / b;
  }

  cikar(int a, int b) {
    return a - b;
  }
}

class ToplamPage extends StatelessWidget {
  ToplamPage({super.key});

  TextEditingController controller = TextEditingController();

  TextEditingController controller2 = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              keyboardType: TextInputType.number,
              controller: controller,
              decoration: InputDecoration(
                hintText: 'İlk sayı',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),
            TextField(
              keyboardType: TextInputType.number,
              controller: controller2,
              decoration: InputDecoration(
                hintText: 'İkinci sayı',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    Functions functions = Functions();
                    int a = int.parse(controller.text);
                    int b = int.parse(controller2.text);
                    int sonuc = functions.topla(a, b);
                    print('Toplama sonucu: $sonuc');
                  },
                  child: Text('Topla'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Functions functions = Functions();
                    int a = int.parse(controller.text);
                    int b = int.parse(controller2.text);
                    int sonuc = functions.cikar(a, b);
                    print('Çıkarma sonucu: $sonuc');
                  },
                  child: Text('Çıkar'),
                ),
              ],
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    Functions functions = Functions();
                    int a = int.parse(controller.text);
                    int b = int.parse(controller2.text);
                    int sonuc = functions.carp(a, b);
                    print('Çarpma sonucu: $sonuc');
                  },
                  child: Text('Çarp'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Functions functions = Functions();
                    int a = int.parse(controller.text);
                    int b = int.parse(controller2.text);
                    double sonuc = functions.bol(a, b);
                    print('Bölme sonucu: $sonuc');
                  },
                  child: Text('Böl'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
