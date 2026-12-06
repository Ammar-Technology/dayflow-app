class SearchProjection {
  final String id;
  final String? parentId;
  final String searchKey;
  final bool isDone;
  final int? dueDay;
  final String? categoryId;

  const SearchProjection({
    required this.id,
    required this.parentId,
    required this.searchKey,
    required this.isDone,
    required this.dueDay,
    required this.categoryId,
  });
}
