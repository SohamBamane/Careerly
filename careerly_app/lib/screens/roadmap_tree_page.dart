import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/roadmap.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import 'skill_detail_page.dart';

class RoadmapTreePage extends StatefulWidget {
  final Map<String, dynamic>? roadmap;

  const RoadmapTreePage({super.key, this.roadmap});

  @override
  State<RoadmapTreePage> createState() => _RoadmapTreePageState();
}

class _RoadmapTreePageState extends State<RoadmapTreePage> {
  late final Map<String, dynamic> roadmapData;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    dynamic root = widget.roadmap ?? {};
    Map<String, dynamic> data = {};

    try {
      if (root is String) {
        final decoded = jsonDecode(root);
        root = decoded;
      }

      if (root is Map) {
        final mapRoot = Map<String, dynamic>.from(root);
        data = mapRoot.containsKey('roadmap')
            ? Map<String, dynamic>.from(mapRoot['roadmap'])
            : mapRoot;
      } else if (root is List && root.isNotEmpty && root[0] is Map) {
        data = Map<String, dynamic>.from(root[0]);
      } else {
        data = {};
      }
    } catch (e) {
      data = {};
    }

    final fallback = {
      "_id": "sample_id",
      "careerGoal": "Data Analyst",
      "stages": [
        {
          "title": "Stage 1: Foundations",
          "estimated_weeks": 4,
          "skills": [
            {
              "name": "Excel Basics",
              "description": "Learn spreadsheets and formulas",
              "estimated_hours": 12,
              "project": "Create a budget tracker",
              "completed": false,
            },
            {
              "name": "SQL Fundamentals",
              "description": "Learn to query databases",
              "estimated_hours": 15,
              "project": "Build a student database",
              "completed": false,
            },
          ],
        },
      ],
    };

    roadmapData = (data.isNotEmpty) ? data : fallback;
  }

  void _checkMilestones() {
    int totalSkills = 0;
    int completedSkills = 0;
    int totalStages = 0;
    int completedStages = 0;
    num completedHours = 0;

    final stages = roadmapData["stages"] as List? ?? [];
    totalStages = stages.length;

    for (var stage in stages) {
      final skills = stage["skills"] as List? ?? [];
      int stageCompletedSkills = 0;

      for (var skill in skills) {
        totalSkills++;
        if (skill["completed"] == true) {
          completedSkills++;
          stageCompletedSkills++;
          completedHours += skill["estimated_hours"] ?? 0;
        }
      }

      if (skills.isNotEmpty && stageCompletedSkills == skills.length) {
        completedStages++;
      }
    }

    NotificationService.logProgress();
    NotificationService.checkMilestones(
      completedSkills: completedSkills,
      totalSkills: totalSkills,
      completedStages: completedStages,
      totalStages: totalStages,
      hoursLogged: completedHours.toInt(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List stages = (roadmapData["stages"] is List)
        ? roadmapData["stages"]
        : [];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(roadmapData["careerGoal"] ?? "Unknown"),
        elevation: 0,
      ),
      body: stages.isEmpty
          ? _buildEmptyState()
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _buildProgressHeader()),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _buildStageCard(stages, index),
                      childCount: stages.length,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.map_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'No roadmap available',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Try generating a new roadmap',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildProgressHeader() {
    int totalSkills = 0;
    int completedSkills = 0;
    num totalHours = 0;
    num completedHours = 0;

    for (var stage in roadmapData["stages"] ?? []) {
      for (var skill in stage["skills"] ?? []) {
        totalSkills++;
        totalHours += skill["estimated_hours"] ?? 0;
        if (skill["completed"] == true) {
          completedSkills++;
          completedHours += skill["estimated_hours"] ?? 0;
        }
      }
    }

    final progress = totalSkills > 0 ? (completedSkills / totalSkills) : 0.0;
    final progressPercent = (progress * 100).toStringAsFixed(1);

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  const Color(0xFF2D1B3D),
                  const Color(0xFF5C1636),
                ]
              : [
                  AppTheme.primary,
                  AppTheme.primaryLight,
                ],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stats row
              Row(
                children: [
                  _buildStatCard(
                    icon: Icons.auto_stories_rounded,
                    value: '$completedSkills/$totalSkills',
                    label: 'Skills',
                  ),
                  const SizedBox(width: 12),
                  _buildStatCard(
                    icon: Icons.schedule_rounded,
                    value: '$completedHours/$totalHours',
                    label: 'Hours',
                  ),
                  const SizedBox(width: 12),
                  _buildStatCard(
                    icon: Icons.emoji_events_rounded,
                    value: '$progressPercent%',
                    label: 'Complete',
                    highlight: true,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Progress bar section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Overall Progress',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    '$completedSkills of $totalSkills skills done',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Stack(
                  children: [
                    // Track
                    Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    // Fill
                    FractionallySizedBox(
                      widthFactor: progress.clamp(0.0, 1.0),
                      child: Container(
                        height: 10,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Colors.white, Color(0xFFFAAB6E)],
                          ),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.white.withValues(alpha: 0.4),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    bool highlight = false,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: highlight
              ? Colors.white.withValues(alpha: 0.2)
              : Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: highlight
                ? Colors.white.withValues(alpha: 0.5)
                : Colors.white.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.75),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStageCard(List stages, int stageIndex) {
    final stage = stages[stageIndex] as Map<String, dynamic>? ?? {};
    final List skills = (stage["skills"] is List) ? stage["skills"] : [];
    final completedSkills = skills.where((s) => s["completed"] == true).length;
    final totalSkills = skills.length;
    final stageProgress = totalSkills > 0 ? completedSkills / totalSkills : 0.0;

    final bool isComplete = totalSkills > 0 && completedSkills == totalSkills;
    final bool isInProgress = completedSkills > 0 && !isComplete;

    Color stageColor;
    Color stageBgColor;
    IconData statusIcon;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isComplete) {
      stageColor = AppTheme.success;
      stageBgColor = isDark ? AppTheme.success.withValues(alpha: 0.15) : AppTheme.successLight;
      statusIcon = Icons.check_circle_rounded;
    } else if (isInProgress) {
      stageColor = isDark ? AppTheme.primaryLight : AppTheme.primary;
      stageBgColor = isDark ? AppTheme.primary.withValues(alpha: 0.2) : const Color(0xFFF8E0EC);
      statusIcon = Icons.play_circle_rounded;
    } else {
      stageColor = isDark ? const Color(0xFFB0B7C3) : const Color(0xFF9CA3AF);
      stageBgColor = isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFF3F4F6);
      statusIcon = Icons.lock_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isComplete || isInProgress
              ? stageColor.withValues(alpha: 0.3)
              : Theme.of(context).colorScheme.outline,
          width: isComplete || isInProgress ? 1.5 : 1,
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          childrenPadding: EdgeInsets.zero,
          shape: const Border(),
          collapsedShape: const Border(),
          collapsedTextColor: Theme.of(context).colorScheme.onSurface,
          textColor: Theme.of(context).colorScheme.onSurface,
          collapsedIconColor: isDark ? Colors.white60 : AppTheme.neutral500,
          iconColor: isDark ? Colors.white60 : AppTheme.neutral500,
          title: Row(
            children: [
              // Stage number badge
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: stageBgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(statusIcon, color: stageColor, size: 20),
              ),
              const SizedBox(width: 12),
              // Stage info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stage["title"] ?? "Untitled Stage",
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    // Mini progress bar
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: stageProgress,
                              minHeight: 4,
                              backgroundColor: isDark
                                  ? Colors.white12
                                  : const Color(0xFFE5E7EB),
                              valueColor: AlwaysStoppedAnimation<Color>(stageColor),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$completedSkills/$totalSkills',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: stageColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Weeks badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: stageBgColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${stage["estimated_weeks"] ?? stage["estimatedWeeks"] ?? "?"} wks',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: stageColor,
                  ),
                ),
              ),
            ],
          ),
          children: [
            if (skills.isNotEmpty) ...[
              const Divider(height: 1, indent: 16, endIndent: 16),
              const SizedBox(height: 4),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                itemCount: skills.length,
                separatorBuilder: (_, __) => const SizedBox(height: 4),
                itemBuilder: (context, skillIndex) {
                  final skill =
                      skills[skillIndex] as Map<String, dynamic>? ?? {};
                  final bool skillDone = skill["completed"] == true;
                  return _buildSkillTile(skill, skillDone, stageIndex, skillIndex, stageColor);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSkillTile(
    Map<String, dynamic> skill,
    bool skillDone,
    int stageIndex,
    int skillIndex,
    Color stageColor,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SkillDetailPage(
                roadmapId: roadmapData["_id"],
                skill: Skill(
                  id: skill["_id"] ?? "",
                  name: skill["name"] ?? "",
                  description: skill["description"] ?? "",
                  estimatedHours: skill["estimated_hours"] ?? 0,
                  project: skill["project"] ?? "",
                  completed: skill["completed"] ?? false,
                ),
              ),
            ),
          ).then((updated) {
            if (updated != null) {
              skill["completed"] = updated;
              setState(() {});
              if (updated == true) {
                _checkMilestones();
              }
            }
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: skillDone
                ? (isDark
                    ? AppTheme.success.withValues(alpha: 0.1)
                    : AppTheme.successLight.withValues(alpha: 0.5))
                : (isDark
                    ? Colors.white.withValues(alpha: 0.04)
                    : const Color(0xFFF9FAFB)),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: skillDone
                  ? AppTheme.success.withValues(alpha: 0.3)
                  : (isDark ? Colors.white12 : const Color(0xFFE5E7EB)),
            ),
          ),
          child: Row(
            children: [
              // Status indicator
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: skillDone
                      ? AppTheme.success
                      : (isDark ? Colors.white12 : const Color(0xFFE5E7EB)),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  skillDone ? Icons.check_rounded : Icons.school_outlined,
                  color: skillDone
                      ? Colors.white
                      : (isDark ? Colors.white54 : AppTheme.neutral400),
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              // Skill name & hours
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      skill["name"] ?? "Unnamed Skill",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: skillDone
                            ? (isDark ? Colors.white54 : AppTheme.neutral400)
                            : Theme.of(context).colorScheme.onSurface,
                        decoration: skillDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${skill["estimated_hours"] ?? 0} hours',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white60 : AppTheme.neutral400,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: isDark ? Colors.white60 : AppTheme.neutral300,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
