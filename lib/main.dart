import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:learn_word/firebase_options.dart';
import 'package:learn_word/locator/locator.dart';
import 'package:learn_word/pages/landing_page/landing_page.dart';
import 'package:learn_word/view_model/user_provider.dart';
import 'package:learn_word/view_model/view_model.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  FlutterNativeSplash.preserve(
      widgetsBinding: WidgetsFlutterBinding.ensureInitialized());
  setupLocator();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FlutterNativeSplash.remove();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => locator<UserProvider>(),
      child: ChangeNotifierProvider(
        create: (context) => locator<ViewModel>(),
        child: MaterialApp(
          title: 'Flutter Demo',
          home: LandingPage(),
        ),
      ),
    );
  }
}
