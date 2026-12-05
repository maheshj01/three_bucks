import 'package:flutter_test/flutter_test.dart';
import 'package:three_bucks/domain/entities/ledger_entry.dart';
import 'package:three_bucks/domain/services/category_suggester.dart';

void main() {
  group('CategorySuggester', () {
    LedgerEntry e(String note, String cat) =>
        LedgerEntry(id: note, amountCents: 100, categoryId: cat, date: DateTime(2026), note: note);

    final suggester = CategorySuggester([
      e('Kroger', 'food'),
      e('kroger and costco', 'food'),
      e('Costco gas', 'car'),
      e('Costco', 'food'),
      e('Shell gas', 'car'),
    ]);

    test('suggests the most used category for a word', () {
      final s = suggester.suggest('kroger 18');
      expect(s?.categoryId, 'food');
      expect(s?.timesUsed, 2);
      expect(suggester.suggest('gas 40')?.categoryId, 'car');
      expect(suggester.suggest('costco')?.categoryId, 'food');
    });

    test('returns null for unknown words', () {
      expect(suggester.suggest('dentist 90'), isNull);
    });

    test('respects allowed ids', () {
      expect(suggester.suggest('costco', allowedIds: {'car'})?.categoryId, 'car');
    });
  });
}
