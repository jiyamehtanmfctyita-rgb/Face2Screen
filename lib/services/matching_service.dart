import '../models/user_model.dart';
import '../models/casting_call_model.dart';

class MatchingService {
  static double calculateMatchPercentage(UserModel actor, CastingCall casting) {
    double totalScore = 0;

    // 1. Age Match (30%)
    totalScore += calculateAgeScore(actor.age, casting.ageRange) * 0.30;

    // 2. Gender Match (20%)
    totalScore += calculateGenderScore(actor.gender, casting.gender) * 0.20;

    // 3. Height Match (15%)
    totalScore += calculateHeightScore(
      double.tryParse(actor.height) ?? 0,
      casting.heightMin.toDouble(),
    ) * 0.15;

    // 4. Location Match (15%)
    totalScore += calculateLocationScore(actor.location, casting.location) * 0.15;

    // 5. Skills Match (20%)
    totalScore += calculateSkillsScore(actor.skills, casting.skillsRequired) * 0.20;

    return totalScore.clamp(0, 100);
  }

  static double calculateAgeScore(String actorAgeStr, String castingAgeRange) {
    try {
      if (castingAgeRange.toLowerCase() == 'any') return 100;
      
      final actorAge = int.tryParse(actorAgeStr) ?? 0;
      if (actorAge == 0) return 0;

      final rangeParts = castingAgeRange.split('-');
      if (rangeParts.length != 2) return 50; // Fallback for bad format

      final minAge = int.parse(rangeParts[0].trim());
      final maxAge = int.parse(rangeParts[1].trim());

      if (actorAge >= minAge && actorAge <= maxAge) return 100;
      
      // Partial score if close
      if (actorAge >= minAge - 2 && actorAge <= maxAge + 2) return 60;
      
      return 0;
    } catch (e) {
      return 0;
    }
  }

  static double calculateGenderScore(String actorGender, String castingGender) {
    if (castingGender.toLowerCase() == 'any') return 100;
    return actorGender.toLowerCase() == castingGender.toLowerCase() ? 100 : 0;
  }

  static double calculateHeightScore(double actorHeight, double minHeight) {
    return actorHeight >= minHeight ? 1 : 0;
  }

  static double calculateLocationScore(String actorLoc, String castingLoc) {
    if (castingLoc.toLowerCase() == 'any' || castingLoc.isEmpty) return 100;
    if (actorLoc.toLowerCase() == castingLoc.toLowerCase()) return 100;
    
    // Check if within same city/state (simple string contains)
    if (actorLoc.toLowerCase().contains(castingLoc.toLowerCase()) || 
        castingLoc.toLowerCase().contains(actorLoc.toLowerCase())) {
      return 70;
    }
        
    return 0;
  }

  static double calculateSkillsScore(String actorSkillsStr, List<String> requiredSkills) {
    if (requiredSkills.isEmpty) return 100;
    
    final actorSkills = actorSkillsStr.toLowerCase().split(',').map((e) => e.trim()).toSet();
    int matches = 0;
    
    for (var skill in requiredSkills) {
      if (actorSkills.any((s) => s.contains(skill.toLowerCase()) || skill.toLowerCase().contains(s))) {
        matches++;
      }
    }
    
    return (matches / requiredSkills.length) * 100;
  }
}
