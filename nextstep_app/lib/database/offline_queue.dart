import 'package:uuid/uuid.dart';

import '../services/cache_service.dart';

class OfflineQueue {
  OfflineQueue(this._cache);
  final CacheService _cache;
  final _uuid = const Uuid();

  Future<void> enqueue(String path, Map<String, dynamic> payload) async {
    final list = ((_cache.readJson('offline_queue') as List?) ?? []).cast<Map<String, dynamic>>();
    list.add({'id': _uuid.v4(), 'path': path, 'payload': payload, 'created_at': DateTime.now().toIso8601String()});
    await _cache.writeJson('offline_queue', list);
  }

  List<Map<String, dynamic>> pending() {
    return ((_cache.readJson('offline_queue') as List?) ?? []).map((e) => (e as Map).cast<String, dynamic>()).toList();
  }
}
