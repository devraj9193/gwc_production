bool hasValue(String? value) =>
    value != null && value != "null" && value.trim().isNotEmpty;

String tabNameFromIndex({
  required String? index,
  required Map<String, int> tabMap,
  required String defaultTab,
}) {
  final idx = int.tryParse(index ?? '0') ?? 0;

  return tabMap.entries
      .firstWhere(
        (e) => e.value == idx,
    orElse: () => MapEntry(defaultTab, 0),
  )
      .key;
}
