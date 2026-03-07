class Roadmap {
  final String id;
  final String careerGoal;
  final List<Stage> stages;
  final List<WeekSchedule> schedule;
  final RoadmapMeta meta;

  Roadmap({
    required this.id,
    required this.careerGoal,
    required this.stages,
    required this.schedule,
    required this.meta,
  });

  factory Roadmap.fromJson(Map<String, dynamic> json) {
    return Roadmap(
      id: json['_id'] ?? json['id'],
      careerGoal: json['careerGoal'],
      stages: (json['stages'] as List?)?.map((s) => Stage.fromJson(s)).toList() ?? [],
      schedule: (json['schedule'] as List?)
          ?.map((s) => WeekSchedule.fromJson(s))
          .toList() ?? [],
      meta: RoadmapMeta.fromJson(json['meta']),
    );
  }
}

class Stage {
  final String id;
  final String title;
  final int estimatedWeeks;
  final List<Skill> skills;

  Stage({
    required this.id,
    required this.title,
    required this.estimatedWeeks,
    required this.skills,
  });

  factory Stage.fromJson(Map<String, dynamic> json) {
    return Stage(
      id: json['_id'] ?? json['id'],
      title: json['title'],
      estimatedWeeks: json['estimated_weeks'],
      skills: (json['skills'] as List).map((s) => Skill.fromJson(s)).toList(),
    );
  }
}

class Skill {
  final String id;
  final String name;
  final String description;
  final int estimatedHours;
  final String project;
  bool completed;
  final List<dynamic> resources;

  Skill({
    required this.id,
    required this.name,
    required this.description,
    required this.estimatedHours,
    required this.project,
    this.completed = false,
    this.resources = const [],
  });

  factory Skill.fromJson(Map<String, dynamic> json) {
    return Skill(
      id: json['_id'] ?? json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      estimatedHours: json['estimated_hours'] ?? 0,
      project: json['project'] ?? '',
      completed: json['completed'] ?? false,
      resources: json['resources'] ?? [],
    );
  }
}

class WeekSchedule {
  final int week;
  final List<ScheduleItem> items;

  WeekSchedule({required this.week, required this.items});

  factory WeekSchedule.fromJson(Map<String, dynamic> json) {
    return WeekSchedule(
      week: json['week'],
      items: (json['items'] as List)
          .map((i) => ScheduleItem.fromJson(i))
          .toList(),
    );
  }
}

class ScheduleItem {
  final String skill;
  final int hours;

  ScheduleItem({required this.skill, required this.hours});

  factory ScheduleItem.fromJson(Map<String, dynamic> json) {
    return ScheduleItem(skill: json['skill'], hours: json['hours']);
  }
}

class RoadmapMeta {
  final DateTime createdAt;
  final DateTime updatedAt;
  final int weeklyHours;
  final int timelineMonths;
  final List<String> priorSkills;

  RoadmapMeta({
    required this.createdAt,
    required this.updatedAt,
    required this.weeklyHours,
    required this.timelineMonths,
    required this.priorSkills,
  });

  factory RoadmapMeta.fromJson(Map<String, dynamic> json) {
    return RoadmapMeta(
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      weeklyHours: json['weeklyHours'],
      timelineMonths: json['timelineMonths'],
      priorSkills: List<String>.from(json['priorSkills'] ?? []),
    );
  }
}
