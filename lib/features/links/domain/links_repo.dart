import 'package:work_helper/features/links/links.dart';

abstract interface class LinksRepo {
  Stream<List<Link>> watchAll();

  Future<int> add({
    required String title,
    required String url,
    required LinkIconKind icon,
  });

  Future<void> delete({required int id});
}

