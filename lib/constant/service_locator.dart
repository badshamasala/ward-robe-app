import 'package:defalcor/constant/page_manager.dart';
import 'package:get_it/get_it.dart';

GetIt getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  // page state
  getIt.registerLazySingleton<PageManager>(() => PageManager());
}
