class User {
  final String id;
  final String name;
  final String email;
  final UserProfile? profile;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.profile,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] ?? json['id'],
      name: json['name'],
      email: json['email'],
      profile: json['profile'] != null
          ? UserProfile.fromJson(json['profile'])
          : null,
    );
  }
}

class UserProfile {
  final String? careerGoal;
  final List<String> priorSkills;
  final int weeklyHours;
  final int timelineMonths;

  UserProfile({
    this.careerGoal,
    required this.priorSkills,
    required this.weeklyHours,
    required this.timelineMonths,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      careerGoal: json['careerGoal'],
      priorSkills: List<String>.from(json['priorSkills'] ?? []),
      weeklyHours: json['weeklyHours'] ?? 0,
      timelineMonths: json['timelineMonths'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'careerGoal': careerGoal,
      'priorSkills': priorSkills,
      'weeklyHours': weeklyHours,
      'timelineMonths': timelineMonths,
    };
  }
}
