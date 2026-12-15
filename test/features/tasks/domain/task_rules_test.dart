import 'package:dayflow/features/tasks/domain/task_rules.dart';
import 'package:flutter_test/flutter_test.dart';

/// A fixed tree for testing:
/// a
/// ├── b
/// │   └── c
/// └── d

const Map<String, String?> parentById = {
  'a': null,
  'b': 'a',
  'c': 'b',
  'd': 'a',
};

void main() {
  group('TaskRules.isTitleValid', () {
    test('accepts a normal title', () {
      expect(TaskRules.isTitleValid('Buy milk'), isTrue);
    });

    test('rejects empty or whitespace title', () {
      expect(TaskRules.isTitleValid(''), isFalse);
      expect(TaskRules.isTitleValid('   '), isFalse);
    });

    test('rejects a title made only of tabs or newlines', () {
      expect(TaskRules.isTitleValid('\t\t'), isFalse);
      expect(TaskRules.isTitleValid('\n'), isFalse);
    });
  });

  group('TaskRules.wouldCreateCycle', () {
    test('returns false when new parent is null (becomes root)', () {
      expect(
        TaskRules.wouldCreateCycle(
          taskId: 'b',
          newParentId: null,
          parentById: parentById,
        ),
        isFalse,
      );
    });

    test('returns true when new parent is the task itself', () {
      expect(
        TaskRules.wouldCreateCycle(
          taskId: 'b',
          newParentId: 'b',
          parentById: parentById,
        ),
        isTrue,
      );
    });

    test('returns true when moving a task under its direct child', () {
      expect(
        TaskRules.wouldCreateCycle(
          taskId: 'a',
          newParentId: 'b',
          parentById: parentById,
        ),
        isTrue,
      );
    });

    test('returns true when moving a task under a deeper descendant', () {
      expect(
        TaskRules.wouldCreateCycle(
          taskId: 'a',
          newParentId: 'c',
          parentById: parentById,
        ),
        isTrue,
      );
    });

    test('returns false when moving under a safe sibling branch', () {
      expect(
        TaskRules.wouldCreateCycle(
          taskId: 'c',
          newParentId: 'd',
          parentById: parentById,
        ),
        isFalse,
      );
    });

    test('returns false when moving under an ancestor', () {
      expect(
        TaskRules.wouldCreateCycle(
          taskId: 'c',
          newParentId: 'a',
          parentById: parentById,
        ),
        isFalse,
      );
    });

    test('returns false when re-parenting to the same current parent', () {
      expect(
        TaskRules.wouldCreateCycle(
          taskId: 'c',
          newParentId: 'b',
          parentById: parentById,
        ),
        isFalse,
      );
    });

    test('returns false when the new parent is missing from the map', () {
      expect(
        TaskRules.wouldCreateCycle(
          taskId: 'b',
          newParentId: 'missing',
          parentById: parentById,
        ),
        isFalse,
      );
    });
  });

  group('TaskRules.idsToComplete', () {
    test('includes only the task when it has no children', () {
      expect(TaskRules.idsToComplete(taskId: 'c', parentById: parentById), [
        'c',
      ]);
    });

    test('includes the task and its direct children', () {
      expect(
        TaskRules.idsToComplete(taskId: 'b', parentById: parentById),
        unorderedEquals(['b', 'c']),
      );
    });

    test('includes the task and all descendants', () {
      expect(
        TaskRules.idsToComplete(taskId: 'a', parentById: parentById),
        unorderedEquals(['a', 'b', 'c', 'd']),
      );
    });

    test('does not include unrelated siblings when completing a branch', () {
      final ids = TaskRules.idsToComplete(taskId: 'b', parentById: parentById);

      expect(ids, containsAll(['b', 'c']));
      expect(ids, isNot(contains('d')));
      expect(ids, isNot(contains('a')));
    });

    test('returns only the given id when that id is missing from the map', () {
      expect(
        TaskRules.idsToComplete(taskId: 'missing', parentById: parentById),
        ['missing'],
      );
    });
  });

  group('TaskRules.idsToReopen', () {
    test('includes only the task when it is a root', () {
      expect(TaskRules.idsToReopen(taskId: 'a', parentById: parentById), ['a']);
    });

    test('includes the task and its direct parent', () {
      expect(TaskRules.idsToReopen(taskId: 'b', parentById: parentById), [
        'b',
        'a',
      ]);
    });

    test('includes the task and all ancestors', () {
      expect(TaskRules.idsToReopen(taskId: 'c', parentById: parentById), [
        'c',
        'b',
        'a',
      ]);
    });

    test('does not include siblings when reopening a task', () {
      final ids = TaskRules.idsToReopen(taskId: 'c', parentById: parentById);

      expect(ids, ['c', 'b', 'a']);
      expect(ids, isNot(contains('d')));
    });

    test('returns only the given id when that id is missing from the map', () {
      expect(TaskRules.idsToReopen(taskId: 'missing', parentById: parentById), [
        'missing',
      ]);
    });
  });
}
