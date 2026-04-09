import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:work_helper/core/core.dart';
import 'package:work_helper/features/features.dart';

final sl = GetIt.instance;

Future<void> setupServiceLocator({ServiceLocatorOptions options = const ServiceLocatorOptions()}) async {
  sl.registerLazySingleton<AppLogger>(() => const DevAppLogger());

  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);

  sl.registerLazySingleton<AppRouter>(() => AppRouter());

  // Repos
  if (options.enableObjectBox) {
    final obx = await ObjectBoxStore.create();
    sl.registerSingleton<ObjectBoxStore>(obx);
    sl<AppLogger>().info('ObjectBox initialized');

    sl.registerLazySingleton<TasksRepo>(() => ObjectBoxTasksRepo(sl<ObjectBoxStore>(), sl<AppLogger>()));
    sl.registerLazySingleton<NotesRepo>(() => ObjectBoxNotesRepo(sl<ObjectBoxStore>(), sl<AppLogger>()));
    sl.registerLazySingleton<ExpensesRepo>(() => ObjectBoxExpensesRepo(sl<ObjectBoxStore>(), sl<AppLogger>()));
    sl.registerLazySingleton<CalendarRepo>(() => ObjectBoxCalendarRepo(sl<ObjectBoxStore>(), sl<AppLogger>()));
    sl.registerLazySingleton<LinksRepo>(() => ObjectBoxLinksRepo(sl<ObjectBoxStore>(), sl<AppLogger>()));
  } else {
    sl.registerLazySingleton<TasksRepo>(() => InMemoryTasksRepo(sl<AppLogger>()));
    sl.registerLazySingleton<NotesRepo>(() => InMemoryNotesRepo(sl<AppLogger>()));
  }

  // VMs (factories)
  sl.registerFactory<TasksVm>(() => TasksVm(sl<TasksRepo>(), sl<AppLogger>()));
  sl.registerFactory<NotesVm>(() => NotesVm(sl<NotesRepo>(), sl<AppLogger>()));
  sl.registerFactory<ExpensesVm>(() => ExpensesVm(sl<ExpensesRepo>(), sl<AppLogger>()));
  sl.registerFactory<CalendarVm>(() => CalendarVm(sl<CalendarRepo>(), sl<AppLogger>()));
  sl.registerFactory<LinksVm>(() => LinksVm(sl<LinksRepo>(), sl<AppLogger>()));

  sl<AppLogger>().info('Service locator initialized');
}

