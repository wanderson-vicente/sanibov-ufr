import '../models/sync_queue_item.dart';

/// Contrato de sincronização preparado para a Fase 2.
/// Na Fase 1 o aplicativo opera 100% offline usando [NoopSyncPort].
abstract class SyncPort {
  Future<void> enqueue(SyncQueueItem item);
  Future<int> pendingCount();
  Future<void> syncNow();
}

class NoopSyncPort implements SyncPort {
  const NoopSyncPort();

  @override
  Future<void> enqueue(SyncQueueItem item) async {}

  @override
  Future<int> pendingCount() async => 0;

  @override
  Future<void> syncNow() async {}
}
