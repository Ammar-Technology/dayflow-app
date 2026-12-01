final class TaskRules {
  TaskRules._();

  static bool isTitleValid(String title) {
    return title.trim().isNotEmpty;
  }

  static bool wouldCreateCycle({
    required String taskId,
    required String? newParentId,
    required Map<String, String?> parentById,
  }) {
    if (newParentId == null) {
      return false;
    } else if (newParentId == taskId) {
      return true;
    }
    String? current = newParentId;
    while (current != taskId) {
      current = parentById[current];
      if (current == null) {
        return false;
      }
    }
    return true;
  }

  static List<String> idsToComplete({
    required String taskId,
    required Map<String, String?> parentById,
  }) {
    final childrenByParent = <String, List<String>>{};
    for (final entry in parentById.entries) {
      final childId = entry.key;
      final parentId = entry.value;
      if (parentId == null) continue;
      childrenByParent.putIfAbsent(parentId, () => []).add(childId);
    }

    final ids = <String>[];
    final queue = <String>[taskId];

    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      ids.add(current);
      queue.addAll(childrenByParent[current] ?? const []);
    }

    return ids;
  }

  static List<String> idsToReopen({
    required String taskId,
    required Map<String, String?> parentById,
  }) {
    final ids = <String>[];
    String? current = taskId;

    while (current != null) {
      ids.add(current);
      current = parentById[current];
    }

    return ids;
  }
}
