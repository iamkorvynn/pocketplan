import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/models/transaction_type.dart';

void main() {
  group('TransactionType', () {
    test('round-trips income and expense via dbValue', () {
      expect(TransactionType.fromDb('income'), TransactionType.income);
      expect(TransactionType.fromDb('expense'), TransactionType.expense);
      expect(TransactionType.income.label, 'Income');
      expect(TransactionType.expense.label, 'Expense');
    });

    test('throws ArgumentError on unknown dbValue', () {
      expect(() => TransactionType.fromDb('transfer'), throwsArgumentError);
    });
  });
}
