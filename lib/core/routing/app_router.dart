import 'package:auto_route/auto_route.dart';

import 'package:work_helper/core/routing/root_tabs_page.dart';
import 'package:work_helper/features/features.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Page,Route')
final class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
        AutoRoute(
          page: RootTabsRoute.page,
          initial: true,
          children: [
            AutoRoute(page: TasksRoute.page, initial: true),
            AutoRoute(page: NotesRoute.page),
            AutoRoute(page: ExpensesRoute.page),
            AutoRoute(page: CalendarRoute.page),
            AutoRoute(page: LinksRoute.page),
          ],
        ),
      ];
}

