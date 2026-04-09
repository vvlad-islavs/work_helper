import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import 'package:work_helper/core/routing/app_router.dart';

@RoutePage()
final class RootTabsPage extends StatelessWidget {
  const RootTabsPage({super.key});

  static const _items = <({IconData icon, String label})>[
    (icon: Icons.check_circle_outline, label: 'Задачи'),
    (icon: Icons.note_outlined, label: 'Заметки'),
    (icon: Icons.payments_outlined, label: 'Расходы'),
    (icon: Icons.calendar_month_outlined, label: 'Календарь'),
    (icon: Icons.link_outlined, label: 'Ссылки'),
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= 900;

    return AutoTabsScaffold(
      routes: const [
        TasksRoute(),
        NotesRoute(),
        ExpensesRoute(),
        CalendarRoute(),
        LinksRoute(),
      ],
      bottomNavigationBuilder: useRail
          ? null
          : (context, tabsRouter) {
              return NavigationBar(
                selectedIndex: tabsRouter.activeIndex,
                onDestinationSelected: tabsRouter.setActiveIndex,
                destinations: [
                  for (final it in _items) NavigationDestination(icon: Icon(it.icon), label: it.label),
                ],
              );
            },
      transitionBuilder: (context, child, animation) {
        if (!useRail) return FadeTransition(opacity: animation, child: child);

        final tabsRouter = AutoTabsRouter.of(context);
        return Row(
          children: [
            NavigationRail(
              selectedIndex: tabsRouter.activeIndex,
              onDestinationSelected: tabsRouter.setActiveIndex,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final it in _items)
                  NavigationRailDestination(icon: Icon(it.icon), label: Text(it.label)),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: FadeTransition(opacity: animation, child: child)),
          ],
        );
      },
    );
  }
}

