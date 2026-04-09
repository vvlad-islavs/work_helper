import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:work_helper/core/core.dart';
import 'package:work_helper/features/links/links.dart';

@RoutePage()
final class LinksPage extends StatefulWidget {
  const LinksPage({super.key});

  @override
  State<LinksPage> createState() => _LinksPageState();
}

final class _LinksPageState extends State<LinksPage> {
  late final LinksVm vm = sl<LinksVm>();
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ссылки')),
      body: AdaptivePadding(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SearchField(controller: searchController, hintText: 'Поиск по ссылкам', onChanged: vm.setQuery),
            const SizedBox(height: 12),
            Expanded(
              child: ValueListenableBuilder<List<Link>>(
                valueListenable: vm.visible,
                builder: (context, links, _) {
                  if (links.isEmpty) return const Center(child: Text('Пусто. Добавь ссылку.'));
                  return ListView.separated(
                    itemCount: links.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final l = links[i];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          leading: Icon(_iconFor(l.icon)),
                          title: Text(l.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text(l.url, maxLines: 1, overflow: TextOverflow.ellipsis),
                          onTap: () => _openUrl(context, l.url),
                          onLongPress: () => _confirmDeleteLink(context, vm, l),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddLink(context, vm),
        icon: const Icon(Icons.add),
        label: const Text('Добавить'),
      ),
    );
  }
}

Future<void> _confirmDeleteLink(BuildContext context, LinksVm vm, Link l) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Удалить ссылку?'),
        content: Text(l.title),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Отмена')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Удалить')),
        ],
      );
    },
  );
  if (ok == true) {
    await vm.delete(l);
  }
}

IconData _iconFor(LinkIconKind k) => switch (k) {
      LinkIconKind.docs => Icons.description_outlined,
      LinkIconKind.notion => Icons.view_sidebar_outlined,
      LinkIconKind.figma => Icons.design_services_outlined,
      LinkIconKind.zoom => Icons.video_call_outlined,
      LinkIconKind.gmail => Icons.mail_outline,
      LinkIconKind.trello => Icons.view_kanban_outlined,
      LinkIconKind.yandexDisk => Icons.cloud_outlined,
      LinkIconKind.github => Icons.code_outlined,
      LinkIconKind.slack => Icons.forum_outlined,
      LinkIconKind.web => Icons.public,
    };

Future<void> _openUrl(BuildContext context, String raw) async {
  final url = Uri.tryParse(raw.trim());
  if (url == null) return;
  final ok = await launchUrl(url, mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Не удалось открыть ссылку')));
  }
}

Future<void> _showAddLink(BuildContext context, LinksVm vm) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _AddLinkSheet(vm: vm),
  );
}

final class _AddLinkSheet extends StatefulWidget {
  const _AddLinkSheet({required this.vm});

  final LinksVm vm;

  @override
  State<_AddLinkSheet> createState() => _AddLinkSheetState();
}

final class _AddLinkSheetState extends State<_AddLinkSheet> {
  final TextEditingController titleCtrl = TextEditingController();
  final TextEditingController urlCtrl = TextEditingController(text: 'https://');
  final ValueNotifier<LinkIconKind> icon = ValueNotifier(LinkIconKind.web);

  @override
  void dispose() {
    titleCtrl.dispose();
    urlCtrl.dispose();
    icon.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.only(left: 16, right: 16, top: 8, bottom: bottom + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Новая ссылка', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          TextField(controller: titleCtrl, decoration: const InputDecoration(hintText: 'Название')),
          const SizedBox(height: 12),
          TextField(controller: urlCtrl, decoration: const InputDecoration(hintText: 'URL')),
          const SizedBox(height: 12),
          ValueListenableBuilder<LinkIconKind>(
            valueListenable: icon,
            builder: (context, v, _) {
              return DropdownButtonFormField<LinkIconKind>(
                initialValue: v,
                items: LinkIconKind.values
                    .map((e) => DropdownMenuItem(value: e, child: Text(e.name)))
                    .toList(growable: false),
                onChanged: (x) => icon.value = x ?? v,
                decoration: const InputDecoration(labelText: 'Иконка'),
              );
            },
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () async {
              await widget.vm.add(title: titleCtrl.text, url: urlCtrl.text, icon: icon.value);
              if (context.mounted) Navigator.of(context).pop();
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }
}
