import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'roadmap_tree_page.dart';

class RoadmapGenerateScreen extends StatefulWidget {
  const RoadmapGenerateScreen({super.key});

  @override
  State<RoadmapGenerateScreen> createState() => _RoadmapGenerateScreenState();
}

class _RoadmapGenerateScreenState extends State<RoadmapGenerateScreen> {
  final _formKey = GlobalKey<FormState>();
  final goalController = TextEditingController();
  final skillsController = TextEditingController();

  double _weeklyHours = 10;
  double _timelineMonths = 6;
  String _experienceLevel = 'Beginner';

  bool isLoading = false;
  String? error;

  Future<void> handleGenerate() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final careerGoal = goalController.text.trim();
      final priorSkills = skillsController.text
          .split(",")
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      final roadmap = await ApiService.generateRoadmap(
        careerGoal,
        priorSkills,
        _weeklyHours.round(),
        _timelineMonths.round(),
        experienceLevel: _experienceLevel,
      );

      setState(() => isLoading = false);

      if (roadmap != null && mounted) {
        // Check if the response is in the expected format (should have stages)
        if (roadmap['stages'] == null || roadmap['stages'] is! List) {
          debugPrint('🔴 Invalid roadmap format. roadmap keys: ${roadmap.keys}');
          debugPrint('🔴 stages value: ${roadmap['stages']}');
          setState(
            () => error = "Invalid roadmap format received. Please try again.",
          );
          return;
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => RoadmapTreePage(roadmap: roadmap)),
        );
      } else {
        setState(() => error = "Failed to generate roadmap. Please try again.");
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        error = "Error: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    Widget sectionCard({required Widget child}) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: child,
      );
    }

    Widget sectionLabel(String text, {String? subtitle}) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
            ),
          ],
          const SizedBox(height: 10),
        ],
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Generate Roadmap"),
        elevation: 0,
        backgroundColor: Colors.grey.shade100,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Career Goal ──
              sectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    sectionLabel('Career Goal', subtitle: 'What role are you aiming for?'),
                    TextFormField(
                      controller: goalController,
                      decoration: InputDecoration(
                        hintText: "e.g. Full Stack Developer, Data Scientist",
                        prefixIcon: const Icon(Icons.work_outline_rounded),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: primary, width: 1.5),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your career goal';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),

              // ── Prior Skills ──
              sectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    sectionLabel('Prior Skills', subtitle: 'Skills you already know (optional)'),
                    TextFormField(
                      controller: skillsController,
                      decoration: InputDecoration(
                        hintText: "e.g. Python, JavaScript, SQL",
                        prefixIcon: const Icon(Icons.code_rounded),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: primary, width: 1.5),
                        ),
                        helperText: 'Comma separated',
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),

              // ── Experience Level ──
              sectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    sectionLabel('Experience Level', subtitle: 'Where are you starting from?'),
                    Row(
                      children: [
                        _LevelButton(
                          label: 'Beginner',
                          icon: Icons.school_rounded,
                          selected: _experienceLevel == 'Beginner',
                          primary: primary,
                          onTap: () => setState(() => _experienceLevel = 'Beginner'),
                        ),
                        const SizedBox(width: 8),
                        _LevelButton(
                          label: 'Intermediate',
                          icon: Icons.trending_up_rounded,
                          selected: _experienceLevel == 'Intermediate',
                          primary: primary,
                          onTap: () => setState(() => _experienceLevel = 'Intermediate'),
                        ),
                        const SizedBox(width: 8),
                        _LevelButton(
                          label: 'Advanced',
                          icon: Icons.workspace_premium_rounded,
                          selected: _experienceLevel == 'Advanced',
                          primary: primary,
                          onTap: () => setState(() => _experienceLevel = 'Advanced'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ── Weekly Hours ──
              sectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.timer_rounded, size: 18, color: primary),
                        const SizedBox(width: 8),
                        const Text(
                          'Weekly Hours',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${_weeklyHours.round()} hrs / week',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 4,
                        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                        overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
                      ),
                      child: Slider(
                        value: _weeklyHours,
                        min: 1,
                        max: 40,
                        divisions: 39,
                        activeColor: primary,
                        inactiveColor: primary.withOpacity(0.15),
                        onChanged: (v) => setState(() => _weeklyHours = v),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('1 hr', style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
                          Text('40 hrs', style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ── Timeline ──
              sectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.calendar_today_rounded, size: 18, color: primary),
                        const SizedBox(width: 8),
                        const Text(
                          'Timeline',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${_timelineMonths.round()} months',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 4,
                        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                        overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
                      ),
                      child: Slider(
                        value: _timelineMonths,
                        min: 1,
                        max: 24,
                        divisions: 23,
                        activeColor: primary,
                        inactiveColor: primary.withOpacity(0.15),
                        onChanged: (v) => setState(() => _timelineMonths = v),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('1 mo', style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
                          Text('24 mo', style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ── Error ──
              if (error != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline_rounded, color: Colors.red.shade700),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          error!,
                          style: TextStyle(color: Colors.red.shade700, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),

              // ── Button ──
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : handleGenerate,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.auto_awesome_rounded, size: 18),
                            SizedBox(width: 8),
                            Text(
                              "Generate Roadmap",
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                ),
              ),
              if (!isLoading) ...[
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    'AI will create a personalized learning path for you',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color primary;
  final VoidCallback onTap;

  const _LevelButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.primary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? primary : Colors.transparent,
            border: Border.all(
              color: selected ? primary : Colors.grey.shade300,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? Colors.white : Colors.grey.shade500,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
