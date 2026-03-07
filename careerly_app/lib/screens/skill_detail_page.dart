import 'package:flutter/material.dart';
import '../models/roadmap.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'youtube_resources_screen.dart';
import 'quiz_screen.dart';

class SkillDetailPage extends StatefulWidget {
  final String roadmapId;
  final Skill skill;
  const SkillDetailPage({
    super.key,
    required this.roadmapId,
    required this.skill,
  });

  @override
  State<SkillDetailPage> createState() => _SkillDetailPageState();
}

class _SkillDetailPageState extends State<SkillDetailPage> {
  bool isUpdating = false;

  Future<void> _toggleCompletion() async {
    setState(() => isUpdating = true);

    try {
      await ApiService.updateSkillProgress(
        widget.roadmapId,
        widget.skill.id,
        !widget.skill.completed,
      );

      setState(() {
        widget.skill.completed = !widget.skill.completed;
        isUpdating = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.skill.completed
                  ? 'Marked ${widget.skill.name} as completed!'
                  : 'Marked ${widget.skill.name} as incomplete',
            ),
            backgroundColor: widget.skill.completed
                ? AppTheme.success
                : AppTheme.warning,
          ),
        );
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            Navigator.pop(context, widget.skill.completed);
          }
        });
      }
    } catch (e) {
      setState(() => isUpdating = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating skill: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  Future<void> _startQuiz() async {
    final passed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => QuizScreen(
          roadmapId: widget.roadmapId,
          skillId: widget.skill.id,
          skillName: widget.skill.name,
        ),
      ),
    );

    if (passed == true && mounted) {
      setState(() => widget.skill.completed = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.skill.name} marked as completed!'),
          backgroundColor: AppTheme.success,
        ),
      );
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) Navigator.pop(context, true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.skill.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        elevation: 0,
        actions: [
          if (isUpdating)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
                ),
              ),
            )
          else
            IconButton(
              icon: Icon(
                widget.skill.completed
                    ? Icons.check_circle
                    : Icons.quiz_outlined,
                color: widget.skill.completed
                    ? AppTheme.success
                    : colorScheme.primary,
              ),
              tooltip: widget.skill.completed ? 'Mark Incomplete' : 'Take Quiz',
              onPressed: widget.skill.completed ? _toggleCompletion : _startQuiz,
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Hero header ──────────────────────────────────────────
            _HeroHeader(skill: widget.skill, isDark: isDark),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Description ────────────────────────────────────
                  _SectionLabel(label: 'Description'),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppTheme.spectralDarkPurple.withValues(alpha: 0.45)
                          : AppTheme.neutral100,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark
                            ? AppTheme.neutral700
                            : AppTheme.neutral200,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      widget.skill.description,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            height: 1.6,
                            color: isDark
                                ? AppTheme.neutral200
                                : AppTheme.neutral700,
                          ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Project Task ────────────────────────────────────
                  _SectionLabel(label: 'Project Task'),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppTheme.info.withValues(alpha: 0.12)
                          : AppTheme.infoLight,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppTheme.info.withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: AppTheme.info.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.assignment_rounded,
                                color: AppTheme.info,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Hands-on Project',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    color: AppTheme.info,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.skill.project,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                height: 1.55,
                                color: isDark
                                    ? AppTheme.neutral200
                                    : AppTheme.neutral700,
                              ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Learning Resources ──────────────────────────────
                  _SectionLabel(
                    label: 'Learning Resources',
                    icon: Icons.auto_stories_rounded,
                    iconColor: AppTheme.spectralCoral,
                  ),
                  const SizedBox(height: 12),
                  _ResourceButton(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => YouTubeResourcesScreen(
                            roadmapId: widget.roadmapId,
                            skillId: widget.skill.id,
                            skillName: widget.skill.name,
                          ),
                        ),
                      );
                    },
                    isDark: isDark,
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: widget.skill.completed
          ? null
          : _QuizCTA(onTap: _startQuiz),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _HeroHeader extends StatelessWidget {
  final Skill skill;
  final bool isDark;
  const _HeroHeader({required this.skill, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final isCompleted = skill.completed;

    final bgColor = isCompleted
        ? (isDark
            ? AppTheme.success.withValues(alpha: 0.12)
            : AppTheme.successLight)
        : (isDark
            ? AppTheme.warning.withValues(alpha: 0.1)
            : AppTheme.warningLight);

    final borderColor = isCompleted
        ? AppTheme.success.withValues(alpha: 0.25)
        : AppTheme.warning.withValues(alpha: 0.35);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          bottom: BorderSide(color: borderColor, width: 1),
        ),
      ),
      child: Row(
        children: [
          // Time chip
          _InfoChip(
            icon: Icons.schedule_rounded,
            label: '${skill.estimatedHours}h estimated',
            color: isDark ? AppTheme.neutral400 : AppTheme.neutral500,
            bgColor: isDark
                ? AppTheme.neutral800.withValues(alpha: 0.6)
                : AppTheme.neutral200,
          ),
          const SizedBox(width: 10),
          // Status badge
          _StatusBadge(isCompleted: isCompleted),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bgColor;
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isCompleted;
  const _StatusBadge({required this.isCompleted});

  @override
  Widget build(BuildContext context) {
    final color = isCompleted ? AppTheme.success : AppTheme.warning;
    final label = isCompleted ? 'Completed' : 'In Progress';
    final icon = isCompleted ? Icons.check_circle_rounded : Icons.timelapse_rounded;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color? iconColor;
  const _SectionLabel({required this.label, this.icon, this.iconColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 7),
        ],
        Text(
          label,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 17,
              ),
        ),
      ],
    );
  }
}

class _ResourceButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool isDark;
  const _ResourceButton({required this.onTap, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [
                    AppTheme.primary.withValues(alpha: 0.55),
                    AppTheme.spectralCoral.withValues(alpha: 0.35),
                  ]
                : [
                    AppTheme.primary.withValues(alpha: 0.08),
                    AppTheme.spectralCoral.withValues(alpha: 0.06),
                  ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppTheme.primary.withValues(alpha: isDark ? 0.4 : 0.2),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.play_circle_filled_rounded,
                color: isDark ? AppTheme.primaryLight : AppTheme.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Browse Learning Resources',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: isDark ? AppTheme.primaryLight : AppTheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Videos, articles & curated links',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isDark
                              ? AppTheme.neutral400
                              : AppTheme.neutral500,
                        ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: isDark ? AppTheme.neutral400 : AppTheme.neutral400,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuizCTA extends StatelessWidget {
  final VoidCallback onTap;
  const _QuizCTA({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primary,
                  AppTheme.spectralCoral,
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: isDark
                  ? []
                  : [
                      BoxShadow(
                        color: AppTheme.primary.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: ElevatedButton.icon(
              onPressed: onTap,
              icon: const Icon(Icons.quiz_rounded, size: 20),
              label: const Text(
                'Take Skill Quiz to Complete',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
