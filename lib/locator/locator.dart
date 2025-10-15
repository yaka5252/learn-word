import 'package:get_it/get_it.dart';
import 'package:learn_word/repository/repository.dart';
import 'package:learn_word/services/firebase_auth_services.dart';
import 'package:learn_word/services/firebase_database.dart';
import 'package:learn_word/services/firestore_duello_services.dart';
import 'package:learn_word/services/firestore_kelime_services.dart';
import 'package:learn_word/services/firestore_takim_services.dart';
import 'package:learn_word/services/firestore_user_services.dart';
import 'package:learn_word/services/yapay_zeka_services.dart';
import 'package:learn_word/view_model/auth_services_provider.dart';
import 'package:learn_word/view_model/kelime_provider.dart';
import 'package:learn_word/view_model/takim_provider.dart';
import 'package:learn_word/view_model/user_provider.dart';
import 'package:learn_word/view_model/view_model.dart';

final GetIt locator = GetIt.instance;
void setupLocator() {
  locator.registerLazySingleton<FirebaseDatabase>(() => FirebaseDatabase());
  locator.registerLazySingleton<FirebaseAuthServices>(
      () => FirebaseAuthServices());
  locator.registerLazySingleton<Repository>(() => Repository());
  locator.registerLazySingleton<ViewModel>(() => ViewModel());

  locator.registerLazySingleton<FirestoreDuelloServices>(
      () => FirestoreDuelloServices());
  locator.registerLazySingleton<FirestoreKelimeServices>(
      () => FirestoreKelimeServices());
  locator.registerLazySingleton<FirestoreTakimServices>(
      () => FirestoreTakimServices());
  locator.registerLazySingleton<FirestoreUserServices>(
      () => FirestoreUserServices());

  locator.registerLazySingleton<AuthServicesProvider>(
      () => AuthServicesProvider());
  locator.registerLazySingleton<UserProvider>(() => UserProvider());
  locator.registerLazySingleton<TakimProvider>(() => TakimProvider());
  locator.registerLazySingleton<KelimeProvider>(() => KelimeProvider());
  locator.registerLazySingleton<YapayZekaServices>(() => YapayZekaServices());
}
