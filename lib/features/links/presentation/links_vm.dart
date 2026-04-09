import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:work_helper/core/core.dart';
import 'package:work_helper/features/links/links.dart';

final class LinksVm extends ChangeNotifier {
  LinksVm(this._repo, this._logger) {
    _sub = _repo.watchAll().listen(_onAll);
  }

  final LinksRepo _repo;
  final AppLogger _logger;

  final ValueNotifier<String> query = ValueNotifier('');
  final ValueNotifier<List<Link>> visible = ValueNotifier(const []);

  List<Link> _all = const [];
  StreamSubscription<List<Link>>? _sub;

  void _onAll(List<Link> list) {
    _all = list;
    _recompute();
  }

  void setQuery(String v) {
    final q = v.trim();
    if (query.value == q) return;
    query.value = q;
    _recompute();
  }

  Future<void> add({required String title, required String url, required LinkIconKind icon}) async {
    final t = title.trim();
    final u = url.trim();
    if (t.isEmpty || u.isEmpty) return;
    await _repo.add(title: t, url: u, icon: icon);
  }

  Future<void> delete(Link link) => _repo.delete(id: link.id);

  void _recompute() {
    final q = query.value.toLowerCase();
    Iterable<Link> list = _all;
    if (q.isNotEmpty) {
      list = list.where((l) => l.title.toLowerCase().contains(q) || l.url.toLowerCase().contains(q));
    }
    final out = list.toList(growable: false);
    visible.value = out;
    _logger.info('links.visible', data: {'count': out.length});
  }

  @override
  void dispose() {
    _sub?.cancel();
    query.dispose();
    visible.dispose();
    super.dispose();
  }
}

