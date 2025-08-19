import 'dart:math' as math;

import '../../models/user_profile.dart';

/// Computes a symmetric match score in [0, 1] based on shared interests and skills.
class InterestMatcher {
  final double interestsWeight;
  final double skillsWeight;
  final double professionBoost;

  const InterestMatcher({
    this.interestsWeight = 0.6,
    this.skillsWeight = 0.35,
    this.professionBoost = 0.05,
  }) : assert(interestsWeight + skillsWeight + professionBoost <= 1.0);

  double computeMatchScore(UserProfile a, UserProfile b) {
    final interestsScore = _jaccard(a.interests, b.interests);
    final skillsScore = _jaccard(a.skills, b.skills);
    final professionScore = _professionScore(a.profession, b.profession);

    final weighted = (interestsScore * interestsWeight) +
        (skillsScore * skillsWeight) +
        (professionScore * professionBoost);

    return weighted.clamp(0.0, 1.0);
  }

  static double _jaccard(List<String> a, List<String> b) {
    if (a.isEmpty && b.isEmpty) return 0.0;
    final setA = a.map((e) => e.toLowerCase().trim()).toSet();
    final setB = b.map((e) => e.toLowerCase().trim()).toSet();
    final intersection = setA.intersection(setB).length.toDouble();
    final union = setA.union(setB).length.toDouble();
    if (union == 0) return 0.0;
    return intersection / union;
  }

  static double _professionScore(String? a, String? b) {
    if (a == null || b == null) return 0.0;
    if (a.trim().isEmpty || b.trim().isEmpty) return 0.0;
    return a.toLowerCase().trim() == b.toLowerCase().trim() ? 1.0 : 0.0;
  }

  /// Converts a continuous score into a label helpful for UI decisions.
  static String labelForScore(double score) {
    if (score >= 0.75) return 'high';
    if (score >= 0.45) return 'medium';
    return 'low';
  }

  /// Map a raw score to an intent threshold decision.
  static bool shouldNotify(double score, {double threshold = 0.5}) {
    return score >= threshold;
  }
}


