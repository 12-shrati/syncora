import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:hive_test/hive_test.dart';
import 'package:uuid/uuid.dart';
import 'package:syncora/features/sync/domain/entities/sync_queue_item.dart';
import 'package:syncora/features/sync/data/repositories/sync_queue_repository.dart';

void main() {
  late SyncQueueRepositoryImpl repository;

  setUpAll(() async {
    await setUpTestHive();
  });

  tearDownAll(() async {
    await tearDownTestHive();
  });

  setUp(() {
    repository = SyncQueueRepositoryImpl();
  });

  tearDown(() async {
    // Clear the box between tests
    if (Hive.isBoxOpen('sync_queue')) {
      await Hive.box<Map<String, dynamic>>('sync_queue').clear();
    }
  });

  group('SyncQueueRepository Tests', () {
    test('init should initialize repository', () async {
      await repository.init();
      expect(repository, isNotNull);
    });

    test('add should add item to queue', () async {
      await repository.init();
      final item = _createTestItem();

      await repository.add(item);
      final all = await repository.getAll();

      expect(all, isNotEmpty);
      expect(all.first.id, item.id);
    });

    test('update should update existing item', () async {
      await repository.init();
      final item = _createTestItem();
      await repository.add(item);

      final updated = item.copyWith(status: SyncItemStatus.success);
      await repository.update(updated);

      final all = await repository.getAll();
      expect(all.first.status, SyncItemStatus.success);
    });

    test('remove should delete item', () async {
      await repository.init();
      final item = _createTestItem();
      await repository.add(item);

      await repository.remove(item.id);
      final all = await repository.getAll();

      expect(all, isEmpty);
    });

    test('clear should remove all items', () async {
      await repository.init();
      await repository.add(_createTestItem());
      await repository.add(_createTestItem());

      await repository.clear();
      final all = await repository.getAll();

      expect(all, isEmpty);
    });

    test('getPending should return only pending items', () async {
      await repository.init();

      final pending = _createTestItem(status: SyncItemStatus.pending);
      final success = _createTestItem(status: SyncItemStatus.success);

      await repository.add(pending);
      await repository.add(success);

      final pendingItems = await repository.getPending();

      expect(pendingItems.length, 1);
      expect(pendingItems.first.status, SyncItemStatus.pending);
    });

    test('getFailed should return only failed items', () async {
      await repository.init();

      final failed = _createTestItem(status: SyncItemStatus.failed);
      final pending = _createTestItem(status: SyncItemStatus.pending);

      await repository.add(failed);
      await repository.add(pending);

      final failedItems = await repository.getFailed();

      expect(failedItems.length, 1);
      expect(failedItems.first.status, SyncItemStatus.failed);
    });

    test('getAll should return all items', () async {
      await repository.init();
      final item1 = _createTestItem();
      final item2 = _createTestItem();
      await repository.add(item1);
      await repository.add(item2);

      final all = await repository.getAll();
      expect(all.length, 2);
    });
  });
}

// Helper functions
SyncQueueItem _createTestItem({
  String? id,
  String? taskId,
  SyncItemStatus status = SyncItemStatus.pending,
}) {
  final uuid = Uuid();
  return SyncQueueItem(
    id: id ?? uuid.v4(),
    taskId: taskId ?? uuid.v4(),
    type: SyncItemType.create,
    status: status,
    createdAt: DateTime.now(),
    retryCount: 0,
  );
}
