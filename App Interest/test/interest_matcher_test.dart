import 'package:test/test.dart';

import 'package:interes/models/user_profile.dart';
import 'package:interes/services/matching/interest_matcher.dart';

void main() {
  group('InterestMatcher', () {
    final matcher = InterestMatcher();

    UserProfile u({
      required List<String> interests,
      required List<String> skills,
      String? profession,
    }) {
      return UserProfile(
        id: 'x',
        name: 'Test',
        photoUrl: null,
        interests: interests,
        skills: skills,
        profession: profession,
        bio: null,
        isVisible: true,
        isVerified: false,
        rating: 0,
        blockedUserIds: const [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }

    test('zero when no overlap', () {
      final a = u(interests: ['a'], skills: ['x'], profession: 'dev');
      final b = u(interests: ['b'], skills: ['y'], profession: 'pm');
      final score = matcher.computeMatchScore(a, b);
      expect(score, closeTo(0.0, 1e-9));
    });

    test('high when identical', () {
      final a = u(interests: ['photo', 'music'], skills: ['dart'], profession: 'dev');
      final b = u(interests: ['photo', 'music'], skills: ['dart'], profession: 'dev');
      final score = matcher.computeMatchScore(a, b);
      expect(score, closeTo(1.0, 1e-9));
    });

    test('case-insensitive and trimmed', () {
      final a = u(interests: [' Photo '], skills: ['Dart  '], profession: 'Dev');
      final b = u(interests: ['photo'], skills: ['dart'], profession: 'dev');
      final score = matcher.computeMatchScore(a, b);
      expect(score, greaterThan(0.9));
    });

    test('label mapping', () {
      expect(InterestMatcher.labelForScore(0.8), 'high');
      expect(InterestMatcher.labelForScore(0.6), 'medium');
      expect(InterestMatcher.labelForScore(0.2), 'low');
    });
  });
}


