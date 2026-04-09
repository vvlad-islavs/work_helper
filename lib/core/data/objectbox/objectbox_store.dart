import 'package:path_provider/path_provider.dart';

import 'package:work_helper/objectbox.g.dart';

final class ObjectBoxStore {
  ObjectBoxStore._(this.store);

  final Store store;

  static Future<ObjectBoxStore> create() async {
    final dir = await getApplicationDocumentsDirectory();
    final store = await openStore(directory: '${dir.path}/objectbox');
    return ObjectBoxStore._(store);
  }

  void close() {
    store.close();
  }
}

