import 'package:dayflow/core/time/calendar_day.dart';
import 'package:dayflow/database/app_database.dart';
import 'package:dayflow/features/tasks/data/task_mapper.dart';
import 'package:dayflow/features/tasks/data/task_repository_impl.dart';
import 'package:dayflow/features/tasks/domain/task.dart';
import 'package:dayflow/features/tasks/domain/task_repository.dart';
import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/test_database.dart';

const today = CalendarDay(100);
const tomorrow = CalendarDay(101);
final fixedTime = DateTime.utc(2026, 1, 1);

void main() {
  late AppDatabase db;
  late TaskRepositoryImpl repository;

  setUp(() {
    db = openTestDatabase();
    repository = TaskRepositoryImpl(db.tasksDao);
  });

  group('add', () {
    test('saves a valid root task and returns it', () async {
      final task = await repository.add(title: 'Buy milk', sortOrder: 1);

      expect(task, isA<Task>());
      expect(task!.title, 'Buy milk');
      expect(task.parentId, null);
      expect(await remainingIds(db), [task.id]);
    });

    test('rejects an empty or whitespace title and inserts nothing', () async {
      expect(await repository.add(title: '', sortOrder: 1), null);
      expect(await repository.add(title: '   ', sortOrder: 1), null);
      expect(await remainingIds(db), isEmpty);
    });

    test('saves day, minute, and category on a root task', () async {
      await insertCategory(db, id: 'work');

      final task = await repository.add(
        title: 'Standup',
        dueDay: today,
        dueMinute: 9 * 60,
        categoryId: 'work',
        sortOrder: 1,
      );

      final saved = await loadTask(db, task!.id);
      expect(saved.dueDay, today);
      expect(saved.dueMinute, 9 * 60);
      expect(saved.categoryId, 'work');
    });

    test('builds searchKey from lowercase title and description', () async {
      final task = await repository.add(
        title: 'Buy Milk',
        description: 'Two Liters',
        sortOrder: 1,
      );

      expect(task!.searchKey, 'buy milk two liters');
    });

    test('adds a subtask with empty day, minute, and category', () async {
      final parent = await repository.add(
        title: 'Parent',
        dueDay: today,
        sortOrder: 1,
      );

      final child = await repository.add(
        title: 'Child',
        parentId: parent!.id,
        sortOrder: 1,
      );

      expect(child, isA<Task>());
      expect(child!.parentId, parent.id);
      expect(child.dueDay, null);
      expect(child.dueMinute, null);
      expect(child.categoryId, null);
    });

    test('rejects a subtask that has a due day', () async {
      final parent = await repository.add(title: 'Parent', sortOrder: 1);

      final child = await repository.add(
        title: 'Child',
        parentId: parent!.id,
        dueDay: today,
        sortOrder: 1,
      );

      expect(child, null);
      expect(await remainingIds(db), [parent.id]);
    });

    test('rejects a subtask that has a due minute', () async {
      final parent = await repository.add(title: 'Parent', sortOrder: 1);

      final child = await repository.add(
        title: 'Child',
        parentId: parent!.id,
        dueMinute: 30,
        sortOrder: 1,
      );

      expect(child, null);
    });

    test('rejects a subtask that has a category', () async {
      await insertCategory(db, id: 'work');
      final parent = await repository.add(title: 'Parent', sortOrder: 1);

      final child = await repository.add(
        title: 'Child',
        parentId: parent!.id,
        categoryId: 'work',
        sortOrder: 1,
      );

      expect(child, null);
    });

    test(
      'accepts a title with surrounding spaces and keeps the original text',
      () async {
        final task = await repository.add(title: '  Buy milk  ', sortOrder: 1);

        expect(task, isA<Task>());
        expect(task!.title, '  Buy milk  ');
      },
    );

    test('saves a root task that has no due day', () async {
      final task = await repository.add(title: 'Inbox', sortOrder: 1);

      expect(task, isA<Task>());
      expect((await loadTask(db, task!.id)).dueDay, null);
    });

    test('fails when adding a subtask under a missing parent', () async {
      await expectLater(
        repository.add(title: 'Child', parentId: 'missing', sortOrder: 1),
        throwsA(anything),
      );
      expect(await remainingIds(db), isEmpty);
    });

    test('gives two added tasks different ids', () async {
      final first = await repository.add(title: 'One', sortOrder: 1);
      final second = await repository.add(title: 'Two', sortOrder: 2);

      expect(first!.id, isNot(second!.id));
    });
  });

  group('update', () {
    test('updates the title of an existing task', () async {
      final task = await repository.add(title: 'Old', sortOrder: 1);

      final updated = await repository.update(task!.id, title: 'New');

      expect(updated, isTrue);
      expect((await loadTask(db, task.id)).title, 'New');
    });

    test('rebuilds searchKey when only the title changes', () async {
      final task = await repository.add(
        title: 'Buy',
        description: 'Milk',
        sortOrder: 1,
      );

      await repository.update(task!.id, title: 'Call');

      expect((await loadTask(db, task.id)).searchKey, 'call milk');
    });

    test('updates the description and rebuilds searchKey', () async {
      final task = await repository.add(
        title: 'Buy',
        description: 'Milk',
        sortOrder: 1,
      );

      await repository.update(task!.id, description: 'Bread');

      final saved = await loadTask(db, task.id);
      expect(saved.description, 'Bread');
      expect(saved.searchKey, 'buy bread');
    });

    test('keeps old values when a field is null', () async {
      await insertCategory(db, id: 'work');
      final task = await repository.add(
        title: 'Keep',
        description: 'Same',
        categoryId: 'work',
        sortOrder: 1,
      );

      await repository.update(task!.id);

      final saved = await loadTask(db, task.id);
      expect(saved.title, 'Keep');
      expect(saved.description, 'Same');
      expect(saved.categoryId, 'work');
    });

    test('rejects an empty title and leaves the row unchanged', () async {
      final task = await repository.add(title: 'Keep', sortOrder: 1);

      expect(await repository.update(task!.id, title: ''), isFalse);
      expect(await repository.update(task.id, title: '   '), isFalse);
      expect((await loadTask(db, task.id)).title, 'Keep');
    });

    test('returns false when the task does not exist', () async {
      expect(await repository.update('missing', title: 'Nope'), isFalse);
    });

    test('lets a root task change its category', () async {
      await insertCategory(db, id: 'work');
      await insertCategory(db, id: 'home');
      final task = await repository.add(
        title: 'Root',
        categoryId: 'work',
        sortOrder: 1,
      );

      expect(await repository.update(task!.id, categoryId: 'home'), isTrue);
      expect((await loadTask(db, task.id)).categoryId, 'home');
    });

    test('rejects a category change on a subtask', () async {
      await insertCategory(db, id: 'work');
      final parent = await repository.add(title: 'Parent', sortOrder: 1);
      final child = await repository.add(
        title: 'Child',
        parentId: parent!.id,
        sortOrder: 1,
      );

      expect(await repository.update(child!.id, categoryId: 'work'), isFalse);
      expect((await loadTask(db, child.id)).categoryId, null);
    });

    test(
      'does not change children or completion when the title changes',
      () async {
        final parent = await repository.add(title: 'Parent', sortOrder: 1);
        final child = await repository.add(
          title: 'Child',
          parentId: parent!.id,
          sortOrder: 1,
        );
        await repository.setDone(parent.id, isDone: true);

        await repository.update(parent.id, title: 'Renamed');

        expect((await loadTask(db, parent.id)).isDone, isTrue);
        expect((await loadTask(db, child!.id)).title, 'Child');
        expect((await loadTask(db, child.id)).isDone, isTrue);
      },
    );
  });

  group('setDone', () {
    test('marks a leaf done and stores completedAt', () async {
      final task = await repository.add(title: 'Leaf', sortOrder: 1);

      expect(await repository.setDone(task!.id, isDone: true), isTrue);

      final saved = await loadTask(db, task.id);
      expect(saved.isDone, isTrue);
      expect(saved.completedAt, isA<DateTime>());
    });

    test('completing a parent also completes every descendant', () async {
      final tree = await addSampleTree(repository);

      await repository.setDone(tree.parent.id, isDone: true);

      expect((await loadTask(db, tree.parent.id)).isDone, isTrue);
      expect((await loadTask(db, tree.child.id)).isDone, isTrue);
      expect((await loadTask(db, tree.grandchild.id)).isDone, isTrue);
      expect((await loadTask(db, tree.sibling.id)).isDone, isTrue);
    });

    test(
      'completing a branch does not complete the parent or sibling',
      () async {
        final tree = await addSampleTree(repository);

        await repository.setDone(tree.child.id, isDone: true);

        expect((await loadTask(db, tree.child.id)).isDone, isTrue);
        expect((await loadTask(db, tree.grandchild.id)).isDone, isTrue);
        expect((await loadTask(db, tree.parent.id)).isDone, isFalse);
        expect((await loadTask(db, tree.sibling.id)).isDone, isFalse);
      },
    );

    test('reopening a grandchild reopens its parent and root', () async {
      final tree = await addSampleTree(repository);
      await repository.setDone(tree.parent.id, isDone: true);

      await repository.setDone(tree.grandchild.id, isDone: false);

      expect((await loadTask(db, tree.grandchild.id)).isDone, isFalse);
      expect((await loadTask(db, tree.child.id)).isDone, isFalse);
      expect((await loadTask(db, tree.parent.id)).isDone, isFalse);
      expect((await loadTask(db, tree.sibling.id)).isDone, isTrue);
    });

    test('reopening a parent does not reopen its children', () async {
      final tree = await addSampleTree(repository);
      await repository.setDone(tree.parent.id, isDone: true);

      await repository.setDone(tree.parent.id, isDone: false);

      expect((await loadTask(db, tree.parent.id)).isDone, isFalse);
      expect((await loadTask(db, tree.child.id)).isDone, isTrue);
      expect((await loadTask(db, tree.grandchild.id)).isDone, isTrue);
    });

    test('reopening a task clears completedAt', () async {
      final task = await repository.add(title: 'Leaf', sortOrder: 1);
      await repository.setDone(task!.id, isDone: true);

      await repository.setDone(task.id, isDone: false);

      final saved = await loadTask(db, task.id);
      expect(saved.isDone, isFalse);
      expect(saved.completedAt, null);
    });

    test('returns false when the task does not exist', () async {
      expect(await repository.setDone('missing', isDone: true), isFalse);
    });

    test('keeps a completed task done when setDone true is repeated', () async {
      final task = await repository.add(title: 'Leaf', sortOrder: 1);
      await repository.setDone(task!.id, isDone: true);

      expect(await repository.setDone(task.id, isDone: true), isTrue);
      expect((await loadTask(db, task.id)).isDone, isTrue);
    });

    test('keeps an open task open when setDone false is repeated', () async {
      final task = await repository.add(title: 'Leaf', sortOrder: 1);

      expect(await repository.setDone(task!.id, isDone: false), isTrue);
      expect((await loadTask(db, task.id)).isDone, isFalse);
    });
  });

  group('remove and restore', () {
    test('returns null when removing a missing task', () async {
      expect(await repository.remove('missing'), null);
    });

    test('removing a leaf returns only that task', () async {
      final task = await repository.add(title: 'Leaf', sortOrder: 1);

      final removed = await repository.remove(task!.id);

      expect(removed, hasLength(1));
      expect(removed!.single.id, task.id);
      expect(await remainingIds(db), isEmpty);
    });

    test('removing a parent returns the parent then descendants and deletes the tree', () async {
      final tree = await addSampleTree(repository);
      final other = await repository.add(title: 'Other', sortOrder: 2);

      final removed = await repository.remove(tree.parent.id);
      final removedIds = [for (final task in removed!) task.id];

      expect(removedIds.first, tree.parent.id);
      expect(removedIds.toSet(), {
        tree.parent.id,
        tree.child.id,
        tree.grandchild.id,
        tree.sibling.id,
      });
      expect(await remainingIds(db), [other!.id]);
    });

    test('keeps a sibling root after deleting another root', () async {
      final keep = await repository.add(title: 'Keep', sortOrder: 1);
      final remove = await repository.add(title: 'Remove', sortOrder: 2);

      await repository.remove(remove!.id);

      expect(await remainingIds(db), [keep!.id]);
    });

    test('remove then restore brings the full tree back', () async {
      final tree = await addSampleTree(repository);
      await repository.setDone(tree.child.id, isDone: true);
      final beforeChild = await loadTask(db, tree.child.id);

      final removed = await repository.remove(tree.parent.id);
      await repository.restore(removed!);

      expect((await remainingIds(db)).toSet(), {
        tree.parent.id,
        tree.child.id,
        tree.grandchild.id,
        tree.sibling.id,
      });
      final restoredChild = await loadTask(db, tree.child.id);
      expect(restoredChild.title, beforeChild.title);
      expect(restoredChild.sortOrder, beforeChild.sortOrder);
      expect(restoredChild.isDone, isTrue);
      expect((await loadTask(db, tree.grandchild.id)).parentId, tree.child.id);
    });

    test('restore with an empty list leaves the database unchanged', () async {
      final task = await repository.add(title: 'Keep', sortOrder: 1);

      await repository.restore([]);

      expect(await remainingIds(db), [task!.id]);
    });

    test('restore brings back completedAt, dueDay, and searchKey', () async {
      final task = await repository.add(
        title: 'Buy Milk',
        dueDay: today,
        sortOrder: 1,
      );
      await repository.setDone(task!.id, isDone: true);
      final before = await loadTask(db, task.id);

      final removed = await repository.remove(task.id);
      await repository.restore(removed!);

      final restored = await loadTask(db, task.id);
      expect(restored.completedAt, before.completedAt);
      expect(restored.dueDay, today);
      expect(restored.searchKey, before.searchKey);
    });
  });

  group('move', () {
    group('general rejection', () {
      test('returns false when the task does not exist', () async {
        expect(await repository.move('missing', dueDay: today), isFalse);
      });

      test(
        'returns false when newParentId is neither a String nor null',
        () async {
          final task = await repository.add(title: 'Root', sortOrder: 1);

          expect(await repository.move(task!.id, newParentId: 12), isFalse);
          expect((await loadTask(db, task.id)).parentId, null);
        },
      );

      test('returns false when the new parent does not exist', () async {
        final task = await repository.add(
          title: 'Root',
          dueDay: today,
          sortOrder: 1,
        );

        expect(
          await repository.move(task!.id, newParentId: 'missing-parent'),
          isFalse,
        );
        expect((await loadTask(db, task.id)).parentId, null);
        expect((await loadTask(db, task.id)).dueDay, today);
      });
    });

    group('cycle rejection', () {
      test('rejects moving a task under itself', () async {
        final task = await repository.add(title: 'Root', sortOrder: 1);

        expect(await repository.move(task!.id, newParentId: task.id), isFalse);
        expect((await loadTask(db, task.id)).parentId, null);
      });

      test('rejects moving a parent under its direct child', () async {
        final parent = await repository.add(title: 'Parent', sortOrder: 1);
        final child = await repository.add(
          title: 'Child',
          parentId: parent!.id,
          sortOrder: 1,
        );

        expect(
          await repository.move(parent.id, newParentId: child!.id),
          isFalse,
        );
        expect((await loadTask(db, parent.id)).parentId, null);
      });

      test('rejects moving a parent under a deeper descendant', () async {
        final tree = await addSampleTree(repository);

        expect(
          await repository.move(
            tree.parent.id,
            newParentId: tree.grandchild.id,
          ),
          isFalse,
        );
        expect((await loadTask(db, tree.parent.id)).parentId, null);
        expect(
          (await loadTask(db, tree.grandchild.id)).parentId,
          tree.child.id,
        );
      });
    });

    group('keep current parent', () {
      test('lets a root change only its due day', () async {
        final task = await repository.add(
          title: 'Root',
          dueDay: today,
          sortOrder: 1,
        );

        expect(await repository.move(task!.id, dueDay: tomorrow), isTrue);

        final saved = await loadTask(db, task.id);
        expect(saved.parentId, null);
        expect(saved.dueDay, tomorrow);
      });

      test('lets a root change only its sortOrder', () async {
        final task = await repository.add(title: 'Root', sortOrder: 1);

        expect(await repository.move(task!.id, sortOrder: 4), isTrue);
        expect((await loadTask(db, task.id)).sortOrder, 4);
        expect((await loadTask(db, task.id)).parentId, null);
      });

      test('clears rolledFrom when a root is scheduled to a new day', () async {
        await insertRawTask(
          db,
          id: 'rolled',
          dueDay: today.epochDay,
          rolledFrom: today.epochDay - 2,
        );

        expect(await repository.move('rolled', dueDay: tomorrow), isTrue);

        final saved = await loadTask(db, 'rolled');
        expect(saved.dueDay, tomorrow);
        expect(saved.rolledFrom, null);
      });

      test('lets a subtask change only its sortOrder', () async {
        final parent = await repository.add(title: 'Parent', sortOrder: 1);
        final child = await repository.add(
          title: 'Child',
          parentId: parent!.id,
          sortOrder: 1,
        );

        expect(await repository.move(child!.id, sortOrder: 8), isTrue);

        final saved = await loadTask(db, child.id);
        expect(saved.sortOrder, 8);
        expect(saved.parentId, parent.id);
      });

      test('rejects a due day while a subtask keeps its parent', () async {
        final parent = await repository.add(title: 'Parent', sortOrder: 1);
        final child = await repository.add(
          title: 'Child',
          parentId: parent!.id,
          sortOrder: 1,
        );

        expect(await repository.move(child!.id, dueDay: today), isFalse);

        final saved = await loadTask(db, child.id);
        expect(saved.parentId, parent.id);
        expect(saved.dueDay, null);
      });

      test(
        'returns true when an existing task is moved with no field changes',
        () async {
          final task = await repository.add(title: 'Root', sortOrder: 1);

          expect(await repository.move(task!.id), isTrue);
          expect((await loadTask(db, task.id)).title, 'Root');
        },
      );
    });

    group('reparent', () {
      test(
        'turns a root into a subtask and clears its own day fields',
        () async {
          await insertCategory(db, id: 'work');
          await insertRawTask(
            db,
            id: 'root',
            dueDay: today.epochDay,
            dueMinute: 90,
            categoryId: 'work',
            rolledFrom: today.epochDay - 1,
          );
          final parent = await repository.add(title: 'Parent', sortOrder: 2);

          expect(
            await repository.move('root', newParentId: parent!.id),
            isTrue,
          );

          final saved = await loadTask(db, 'root');
          expect(saved.parentId, parent.id);
          expect(saved.dueDay, null);
          expect(saved.dueMinute, null);
          expect(saved.categoryId, null);
          expect(saved.rolledFrom, null);
        },
      );

      test('moves a subtask from one parent to another', () async {
        final first = await repository.add(title: 'First', sortOrder: 1);
        final second = await repository.add(title: 'Second', sortOrder: 2);
        final child = await repository.add(
          title: 'Child',
          parentId: first!.id,
          sortOrder: 1,
        );

        expect(
          await repository.move(child!.id, newParentId: second!.id),
          isTrue,
        );

        final saved = await loadTask(db, child.id);
        expect(saved.parentId, second.id);
        expect(saved.dueDay, null);
        expect(saved.categoryId, null);
      });

      test('updates parent and sortOrder in the same move', () async {
        final first = await repository.add(title: 'First', sortOrder: 1);
        final second = await repository.add(title: 'Second', sortOrder: 2);
        final child = await repository.add(
          title: 'Child',
          parentId: first!.id,
          sortOrder: 1,
        );

        expect(
          await repository.move(
            child!.id,
            newParentId: second!.id,
            sortOrder: 9,
          ),
          isTrue,
        );

        final saved = await loadTask(db, child.id);
        expect(saved.parentId, second.id);
        expect(saved.sortOrder, 9);
      });

      test('moves a task onto a safe sibling branch', () async {
        final root = await repository.add(title: 'a', sortOrder: 1);
        final branchB = await repository.add(
          title: 'b',
          parentId: root!.id,
          sortOrder: 1,
        );
        final leafC = await repository.add(
          title: 'c',
          parentId: branchB!.id,
          sortOrder: 1,
        );
        final branchD = await repository.add(
          title: 'd',
          parentId: root.id,
          sortOrder: 2,
        );

        expect(
          await repository.move(leafC!.id, newParentId: branchD!.id),
          isTrue,
        );
        expect((await loadTask(db, leafC.id)).parentId, branchD.id);
      });

      test('succeeds when reparenting to the same current parent', () async {
        final parent = await repository.add(title: 'Parent', sortOrder: 1);
        final child = await repository.add(
          title: 'Child',
          parentId: parent!.id,
          sortOrder: 1,
        );

        expect(
          await repository.move(child!.id, newParentId: parent.id),
          isTrue,
        );
        expect((await loadTask(db, child.id)).parentId, parent.id);
      });

      test('keeps children under a moved parent', () async {
        final oldParent = await repository.add(title: 'Old', sortOrder: 1);
        final newParent = await repository.add(title: 'New', sortOrder: 2);
        final moved = await repository.add(
          title: 'Moved',
          parentId: oldParent!.id,
          sortOrder: 1,
        );
        final grandchild = await repository.add(
          title: 'Grandchild',
          parentId: moved!.id,
          sortOrder: 1,
        );

        await repository.move(moved.id, newParentId: newParent!.id);

        expect((await loadTask(db, moved.id)).parentId, newParent.id);
        expect((await loadTask(db, grandchild!.id)).parentId, moved.id);
      });

      test(
        'rejects turning a root into a subtask when dueDay is also passed',
        () async {
          final parent = await repository.add(title: 'Parent', sortOrder: 1);
          final root = await repository.add(
            title: 'Root',
            dueDay: today,
            sortOrder: 2,
          );

          expect(
            await repository.move(
              root!.id,
              newParentId: parent!.id,
              dueDay: tomorrow,
            ),
            isFalse,
          );

          final saved = await loadTask(db, root.id);
          expect(saved.parentId, null);
          expect(saved.dueDay, today);
        },
      );
    });

    group('promote to root', () {
      test(
        'clears parentId when a subtask is moved with newParentId null',
        () async {
          final parent = await repository.add(title: 'Parent', sortOrder: 1);
          final child = await repository.add(
            title: 'Child',
            parentId: parent!.id,
            sortOrder: 1,
          );

          expect(await repository.move(child!.id, newParentId: null), isTrue);
          expect((await loadTask(db, child.id)).parentId, null);
        },
      );

      test('saves the new due day when a subtask is promoted', () async {
        final parent = await repository.add(title: 'Parent', sortOrder: 1);
        final child = await repository.add(
          title: 'Child',
          parentId: parent!.id,
          sortOrder: 1,
        );

        expect(
          await repository.move(child!.id, newParentId: null, dueDay: today),
          isTrue,
        );

        final saved = await loadTask(db, child.id);
        expect(saved.parentId, null);
        expect(saved.dueDay, today);
      });

      test(
        'keeps the stored day when a subtask is promoted without dueDay',
        () async {
          final parent = await repository.add(title: 'Parent', sortOrder: 1);
          final child = await repository.add(
            title: 'Child',
            parentId: parent!.id,
            sortOrder: 1,
          );

          await repository.move(child!.id, newParentId: null);

          expect((await loadTask(db, child.id)).dueDay, null);
        },
      );

      test('leaves the old parent in place after promotion', () async {
        final parent = await repository.add(title: 'Parent', sortOrder: 1);
        final child = await repository.add(
          title: 'Child',
          parentId: parent!.id,
          sortOrder: 1,
        );

        await repository.move(child!.id, newParentId: null);

        expect(await remainingIds(db), containsAll([parent.id, child.id]));
        expect((await loadTask(db, parent.id)).parentId, null);
      });

      test('keeps children under a promoted task', () async {
        final parent = await repository.add(title: 'Parent', sortOrder: 1);
        final child = await repository.add(
          title: 'Child',
          parentId: parent!.id,
          sortOrder: 1,
        );
        final grandchild = await repository.add(
          title: 'Grandchild',
          parentId: child!.id,
          sortOrder: 1,
        );

        await repository.move(child.id, newParentId: null);

        expect((await loadTask(db, child.id)).parentId, null);
        expect((await loadTask(db, grandchild!.id)).parentId, child.id);
      });

      test('promoting a deep grandchild only detaches that task', () async {
        final tree = await addSampleTree(repository);

        await repository.move(tree.grandchild.id, newParentId: null);

        expect((await loadTask(db, tree.grandchild.id)).parentId, null);
        expect((await loadTask(db, tree.child.id)).parentId, tree.parent.id);
        expect((await loadTask(db, tree.parent.id)).parentId, null);
      });

      test(
        'keeps an existing root as a root and can assign a new due day',
        () async {
          final task = await repository.add(
            title: 'Root',
            dueDay: today,
            sortOrder: 1,
          );

          expect(
            await repository.move(
              task!.id,
              newParentId: null,
              dueDay: tomorrow,
            ),
            isTrue,
          );

          final saved = await loadTask(db, task.id);
          expect(saved.parentId, null);
          expect(saved.dueDay, tomorrow);
        },
      );
    });
  });

  group('reorder', () {
    test('updates sortOrder for an existing task', () async {
      final task = await repository.add(title: 'Root', sortOrder: 1);

      expect(await repository.reorder(id: task!.id, sortOrder: 3.5), isTrue);
      expect((await loadTask(db, task.id)).sortOrder, 3.5);
    });

    test('reorders a subtask without changing its parent', () async {
      final parent = await repository.add(title: 'Parent', sortOrder: 1);
      final child = await repository.add(
        title: 'Child',
        parentId: parent!.id,
        sortOrder: 1,
      );

      expect(await repository.reorder(id: child!.id, sortOrder: 4), isTrue);

      final saved = await loadTask(db, child.id);
      expect(saved.sortOrder, 4);
      expect(saved.parentId, parent.id);
    });

    test('does not change other fields', () async {
      final task = await repository.add(
        title: 'Root',
        description: 'Note',
        dueDay: today,
        sortOrder: 1,
      );

      await repository.reorder(id: task!.id, sortOrder: 9);

      final saved = await loadTask(db, task.id);
      expect(saved.title, 'Root');
      expect(saved.description, 'Note');
      expect(saved.dueDay, today);
      expect(saved.isDone, isFalse);
    });

    test('returns false when the task does not exist', () async {
      expect(await repository.reorder(id: 'missing', sortOrder: 1), isFalse);
    });
  });
}

class SampleTree {
  const SampleTree({
    required this.parent,
    required this.child,
    required this.grandchild,
    required this.sibling,
  });

  final Task parent;
  final Task child;
  final Task grandchild;
  final Task sibling;
}

Future<SampleTree> addSampleTree(TaskRepository repository) async {
  final parent = await repository.add(
    title: 'Parent',
    dueDay: today,
    sortOrder: 1,
  );
  final child = await repository.add(
    title: 'Child',
    parentId: parent!.id,
    sortOrder: 1,
  );
  final grandchild = await repository.add(
    title: 'Grandchild',
    parentId: child!.id,
    sortOrder: 1,
  );
  final sibling = await repository.add(
    title: 'Sibling',
    parentId: parent.id,
    sortOrder: 2,
  );
  return SampleTree(
    parent: parent,
    child: child,
    grandchild: grandchild!,
    sibling: sibling!,
  );
}

Future<void> insertCategory(AppDatabase db, {required String id}) {
  return db
      .into(db.categories)
      .insert(
        CategoriesCompanion.insert(id: id, name: id, color: 1, sortOrder: 0),
      );
}

Future<void> insertRawTask(
  AppDatabase db, {
  required String id,
  int? dueDay,
  int? dueMinute,
  int? rolledFrom,
  String? categoryId,
}) {
  return db.tasksDao
      .into(db.tasks)
      .insert(
        TasksCompanion.insert(
          id: id,
          title: id,
          sortOrder: 1,
          searchKey: id,
          createdAt: fixedTime,
          updatedAt: fixedTime,
          dueDay: Value(dueDay),
          dueMinute: Value(dueMinute),
          rolledFrom: Value(rolledFrom),
          categoryId: Value(categoryId),
        ),
      );
}

Future<Task> loadTask(AppDatabase db, String id) async {
  final row = await (db.select(
    db.tasks,
  )..where((task) => task.id.equals(id))).getSingle();
  return TaskMapper.toDomain(row);
}

Future<List<String>> remainingIds(AppDatabase db) async {
  final rows = await db.select(db.tasks).get();
  final ids = [for (final row in rows) row.id]..sort();
  return ids;
}
