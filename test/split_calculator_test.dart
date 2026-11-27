import 'package:flutter_test/flutter_test.dart';
import 'package:splitwise_app/utils/split_calculator.dart';

void main() {
  group('SplitCalculator - Equal Split', () {
    test('splits evenly when divisible', () {
      final res = SplitCalculator.calculateEqualSplit(
        totalAmount: 90.0,
        memberIds: ['alice', 'bob', 'charlie'],
      );
      expect(res.isValid, isTrue);
      expect(res.splits.length, equals(3));
      expect(res.splits[0].amount, equals(30.0));
      expect(res.splits[1].amount, equals(30.0));
      expect(res.splits[2].amount, equals(30.0));
    });

    test('handles rounding remainders without losing cents (\$100 across 3 people)', () {
      final res = SplitCalculator.calculateEqualSplit(
        totalAmount: 100.0,
        memberIds: ['alice', 'bob', 'charlie'],
      );
      expect(res.isValid, isTrue);
      expect(res.splits.length, equals(3));
      // 10000 cents / 3 = 3333 cents with 1 remainder => 33.34, 33.33, 33.33
      expect(res.splits[0].amount, equals(33.34));
      expect(res.splits[1].amount, equals(33.33));
      expect(res.splits[2].amount, equals(33.33));

      final totalSum = res.splits.fold(0.0, (sum, s) => sum + s.amount);
      expect((totalSum - 100.0).abs() < 0.001, isTrue);
    });

    test('fails on empty members or non-positive amount', () {
      final res1 = SplitCalculator.calculateEqualSplit(totalAmount: 50.0, memberIds: []);
      expect(res1.isValid, isFalse);

      final res2 = SplitCalculator.calculateEqualSplit(totalAmount: 0.0, memberIds: ['alice']);
      expect(res2.isValid, isFalse);
    });
  });

  group('SplitCalculator - Exact Split', () {
    test('succeeds when amounts sum exactly to total', () {
      final res = SplitCalculator.calculateExactSplit(
        totalAmount: 50.0,
        amounts: {'alice': 20.0, 'bob': 30.0},
      );
      expect(res.isValid, isTrue);
      expect(res.splits.length, equals(2));
    });

    test('fails when amounts do not match total', () {
      final res = SplitCalculator.calculateExactSplit(
        totalAmount: 50.0,
        amounts: {'alice': 20.0, 'bob': 25.0},
      );
      expect(res.isValid, isFalse);
      expect(res.errorMessage, contains('Need \$5.00 more'));
    });
  });

  group('SplitCalculator - Percentage Split', () {
    test('succeeds with 100% split', () {
      final res = SplitCalculator.calculatePercentageSplit(
        totalAmount: 200.0,
        percentages: {'alice': 50.0, 'bob': 30.0, 'charlie': 20.0},
      );
      expect(res.isValid, isTrue);
      expect(res.splits[0].amount, equals(100.0));
      expect(res.splits[1].amount, equals(60.0));
      expect(res.splits[2].amount, equals(40.0));
    });

    test('fails if percentages do not sum to 100%', () {
      final res = SplitCalculator.calculatePercentageSplit(
        totalAmount: 100.0,
        percentages: {'alice': 50.0, 'bob': 40.0},
      );
      expect(res.isValid, isFalse);
      expect(res.errorMessage, contains('must sum to 100%'));
    });
  });

  group('SplitCalculator - Shares Split', () {
    test('splits proportionally by ratio', () {
      final res = SplitCalculator.calculateSharesSplit(
        totalAmount: 100.0,
        shares: {'alice': 3, 'bob': 1}, // 75% and 25%
      );
      expect(res.isValid, isTrue);
      expect(res.splits[0].amount, equals(75.0));
      expect(res.splits[1].amount, equals(25.0));
    });
  });
}
