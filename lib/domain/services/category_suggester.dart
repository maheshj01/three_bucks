import '../entities/ledger_entry.dart';

class CategorySuggestion {
  const CategorySuggestion(this.categoryId, this.matchedWord, this.timesUsed);

  final String categoryId;
  final String matchedWord;
  final int timesUsed;
}

/// Learns which words in your notes map to which category, from your own
/// history ("kroger" -> Food), and suggests a category for new text.
class CategorySuggester {
  CategorySuggester(Iterable<LedgerEntry> history) {
    for (final e in history) {
      for (final word in _words(e.note)) {
        final perCategory = _counts.putIfAbsent(word, () => {});
        perCategory.update(e.categoryId, (v) => v + 1, ifAbsent: () => 1);
      }
    }
  }

  final Map<String, Map<String, int>> _counts = {};

  static Iterable<String> _words(String text) => text
      .toLowerCase()
      .split(RegExp(r"[^a-z0-9']+"))
      .map((w) => w.replaceAll("'", ''))
      .where((w) => w.length >= 3 && int.tryParse(w) == null);

  CategorySuggestion? suggest(String text, {Set<String>? allowedIds}) {
    CategorySuggestion? best;
    for (final word in _words(text)) {
      final perCategory = _counts[word];
      if (perCategory == null) continue;
      for (final MapEntry(key: id, value: count) in perCategory.entries) {
        if (allowedIds != null && !allowedIds.contains(id)) continue;
        if (best == null || count > best.timesUsed) {
          best = CategorySuggestion(id, word, count);
        }
      }
    }
    return best;
  }
}
