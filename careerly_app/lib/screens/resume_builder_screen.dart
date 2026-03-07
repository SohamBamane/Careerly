import 'package:flutter/material.dart';
import '../models/resume_model.dart';
import '../services/resume_api_service.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'resume_preview_screen.dart';

class ResumeBuilderScreen extends StatefulWidget {
  final Resume? existingResume;
  final String? pdfExtractedText;

  const ResumeBuilderScreen({
    super.key,
    this.existingResume,
    this.pdfExtractedText,
  });

  @override
  State<ResumeBuilderScreen> createState() => _ResumeBuilderScreenState();
}

class _ResumeBuilderScreenState extends State<ResumeBuilderScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;
  String? _aiLoadingKey;

  // Personal Info controllers
  final _titleCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _roleCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _linkedinCtrl = TextEditingController();
  final _githubCtrl = TextEditingController();

  // Summary
  final _summaryCtrl = TextEditingController();

  // Dynamic sections
  List<Experience> _experiences = [];
  List<Education> _educations = [];
  List<String> _skills = [];
  List<Project> _projects = [];
  List<Certification> _certifications = [];

  final _newSkillCtrl = TextEditingController();

  static const _stepLabels = [
    'Info',
    'Summary',
    'Experience',
    'Education',
    'Skills',
    'Projects',
    'Certs',
  ];

  static const _stepIcons = [
    Icons.person_outline_rounded,
    Icons.subject_rounded,
    Icons.work_outline_rounded,
    Icons.school_outlined,
    Icons.build_outlined,
    Icons.rocket_launch_outlined,
    Icons.workspace_premium_outlined,
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 7, vsync: this);
    _tabController.addListener(() => setState(() {}));
    _prefillData();
  }

  Future<void> _prefillData() async {
    if (widget.existingResume != null) {
      _loadFromResume(widget.existingResume!);
      return;
    }
    if (widget.pdfExtractedText != null) {
      _parseFromPdfText(widget.pdfExtractedText!);
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showAutoFillDialog();
    });
  }

  void _loadFromResume(Resume r) {
    _titleCtrl.text = r.title;
    _nameCtrl.text = r.personalInfo.name;
    _roleCtrl.text = r.personalInfo.role;
    _emailCtrl.text = r.personalInfo.email;
    _phoneCtrl.text = r.personalInfo.phone;
    _locationCtrl.text = r.personalInfo.location;
    _linkedinCtrl.text = r.personalInfo.linkedin;
    _githubCtrl.text = r.personalInfo.github;
    _summaryCtrl.text = r.summary;
    setState(() {
      _experiences = List.from(r.experience);
      _educations = List.from(r.education);
      _skills = List.from(r.skills);
      _projects = List.from(r.projects);
      _certifications = List.from(r.certifications);
    });
  }

  void _parseFromPdfText(String text) {
    final lines =
        text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
    if (lines.isNotEmpty) _nameCtrl.text = lines[0];
    final emailMatch =
        RegExp(r'[\w.+-]+@[\w-]+\.[a-zA-Z]{2,}').firstMatch(text);
    if (emailMatch != null) _emailCtrl.text = emailMatch.group(0)!;
    final phoneMatch = RegExp(
            r'[\+]?[(]?[0-9]{1,4}[)]?[-\s\.]?[0-9]{3}[-\s\.]?[0-9]{4,10}')
        .firstMatch(text);
    if (phoneMatch != null) _phoneCtrl.text = phoneMatch.group(0)!;
    final linkedinMatch =
        RegExp(r'linkedin\.com/in/[\w-]+', caseSensitive: false).firstMatch(text);
    if (linkedinMatch != null) _linkedinCtrl.text = linkedinMatch.group(0)!;
    final githubMatch =
        RegExp(r'github\.com/[\w-]+', caseSensitive: false).firstMatch(text);
    if (githubMatch != null) _githubCtrl.text = githubMatch.group(0)!;
    _summaryCtrl.text = lines.take(5).skip(1).join(' ');
    _titleCtrl.text = 'Imported Resume';
  }

  Future<void> _showAutoFillDialog() async {
    if (!mounted) return;
    final choice = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Auto-fill from Profile?'),
        content: const Text(
          'Would you like to pre-fill your name and skills from your existing Careerly profile?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Start Blank', style: TextStyle(color: AppTheme.neutral600)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Auto-fill', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (choice == true) {
      final profile = await ApiService.getUserProfile();
      if (profile != null && mounted) {
        final user = profile['user'] ?? profile;
        setState(() {
          _nameCtrl.text = user['name'] ?? '';
          _emailCtrl.text = user['email'] ?? '';
          final priorSkills = user['profile']?['priorSkills'];
          if (priorSkills is List) {
            _skills = List<String>.from(priorSkills);
          }
        });
      }
    }
  }

  Resume _buildResumeFromForm() {
    return Resume(
      id: widget.existingResume?.id ?? '',
      title: _titleCtrl.text.trim().isEmpty ? 'My Resume' : _titleCtrl.text.trim(),
      personalInfo: PersonalInfo(
        name: _nameCtrl.text.trim(),
        role: _roleCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        location: _locationCtrl.text.trim(),
        linkedin: _linkedinCtrl.text.trim(),
        github: _githubCtrl.text.trim(),
      ),
      summary: _summaryCtrl.text.trim(),
      experience: _experiences,
      education: _educations,
      skills: _skills,
      projects: _projects,
      certifications: _certifications,
    );
  }

  Future<void> _save({bool andPreview = false}) async {
    setState(() => _isSaving = true);
    final resume = _buildResumeFromForm();
    Resume? saved;

    if (widget.existingResume != null && widget.existingResume!.id.isNotEmpty) {
      saved = await ResumeApiService.updateResume(widget.existingResume!.id, resume);
    } else {
      saved = await ResumeApiService.createResume(resume);
    }

    setState(() => _isSaving = false);

    if (!mounted) return;

    if (saved != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Resume saved successfully'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      if (andPreview) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ResumePreviewScreen(resume: saved!)),
        );
      } else {
        Navigator.pop(context);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Failed to save resume. Check your connection.'),
          backgroundColor: AppTheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  void _previewWithoutSave() {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => ResumePreviewScreen(resume: _buildResumeFromForm())),
    );
  }

  // ─── AI Helpers ────────────────────────────────────────────────

  Widget _aiButton(String key, String label, VoidCallback onPressed) {
    final isLoading = _aiLoadingKey == key;
    return OutlinedButton.icon(
      onPressed: _aiLoadingKey != null ? null : onPressed,
      icon: isLoading
          ? SizedBox(
              width: 13,
              height: 13,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: AppTheme.primary),
            )
          : const Icon(Icons.auto_awesome_rounded, size: 14, color: AppTheme.primary),
      label: Text(
        isLoading ? 'Generating...' : label,
        style: const TextStyle(fontSize: 12, color: AppTheme.primary),
      ),
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: AppTheme.primary),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  Future<void> _aiGenerateSummary() async {
    setState(() => _aiLoadingKey = 'summary');
    final result = await ResumeApiService.aiSuggest('summary', {
      'name': _nameCtrl.text.trim(),
      'role': _roleCtrl.text.trim(),
      'skills': _skills,
      'experienceCount': _experiences.length,
    });
    setState(() => _aiLoadingKey = null);
    if (!mounted) return;
    if (result == null) {
      _snack('AI unavailable. Try again.');
      return;
    }
    _showTextSuggestionSheet('AI-Generated Summary', result.toString(), (text) {
      setState(() => _summaryCtrl.text = text);
    });
  }

  Future<void> _aiSuggestBullets(int expIndex) async {
    final key = 'bullets_$expIndex';
    setState(() => _aiLoadingKey = key);
    final exp = _experiences[expIndex];
    final result = await ResumeApiService.aiSuggest('bullets', {
      'role': exp.role,
      'company': exp.company,
      'techStack': '',
    });
    setState(() => _aiLoadingKey = null);
    if (!mounted) return;
    if (result == null) {
      _snack('AI unavailable. Try again.');
      return;
    }
    final bullets =
        (result as List<dynamic>).map((b) => b.toString()).toList();
    _showBulletSuggestionSheet(bullets,
        (selected) => setState(() => _experiences[expIndex].bullets.addAll(selected)));
  }

  Future<void> _aiSuggestSkills() async {
    setState(() => _aiLoadingKey = 'skills');
    final result = await ResumeApiService.aiSuggest('skills', {
      'role': _roleCtrl.text.trim(),
      'existingSkills': _skills,
    });
    setState(() => _aiLoadingKey = null);
    if (!mounted) return;
    if (result == null) {
      _snack('AI unavailable. Try again.');
      return;
    }
    final suggested =
        (result as List<dynamic>).map((s) => s.toString()).toList();
    _showSkillSuggestionSheet(suggested);
  }

  Future<void> _aiGenerateProjectDesc(int projIndex) async {
    final key = 'projDesc_$projIndex';
    setState(() => _aiLoadingKey = key);
    final proj = _projects[projIndex];
    final result = await ResumeApiService.aiSuggest('projectDescription', {
      'projectName': proj.name,
      'techStack': proj.techStack,
    });
    setState(() => _aiLoadingKey = null);
    if (!mounted) return;
    if (result == null) {
      _snack('AI unavailable. Try again.');
      return;
    }
    _showTextSuggestionSheet('AI-Generated Description', result.toString(), (text) {
      setState(() => _projects[projIndex].description = text);
    });
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ─── Bottom Sheets ─────────────────────────────────────────────

  void _showTextSuggestionSheet(
      String title, String text, void Function(String) onUse) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.fromLTRB(
            20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.neutral200,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.auto_awesome_rounded,
                      color: AppTheme.primary, size: 16),
                ),
                const SizedBox(width: 10),
                Text(title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F8FA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.neutral200),
              ),
              child: Text(text,
                  style: const TextStyle(fontSize: 14, height: 1.6)),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.neutral600,
                      side: BorderSide(color: AppTheme.neutral200),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Dismiss'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      onUse(text);
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: const Text('Use This'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showBulletSuggestionSheet(
      List<String> bullets, void Function(List<String>) onAdd) {
    final selected = List<bool>.filled(bullets.length, true);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(
              20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                      color: AppTheme.neutral200,
                      borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.auto_awesome_rounded,
                        color: AppTheme.primary, size: 16),
                  ),
                  const SizedBox(width: 10),
                  const Text('AI Suggested Bullets',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Text('Select to add',
                      style: TextStyle(
                          fontSize: 12, color: AppTheme.neutral500)),
                ],
              ),
              const SizedBox(height: 12),
              ...bullets.asMap().entries.map((e) => CheckboxListTile(
                    value: selected[e.key],
                    onChanged: (v) =>
                        setSheetState(() => selected[e.key] = v ?? false),
                    title: Text('•  ${e.value}',
                        style: const TextStyle(fontSize: 13)),
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: AppTheme.primary,
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  )),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final toAdd = bullets
                        .asMap()
                        .entries
                        .where((e) => selected[e.key])
                        .map((e) => e.value)
                        .toList();
                    onAdd(toAdd);
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text('Add Selected Bullets'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSkillSuggestionSheet(List<String> suggested) {
    final newSkills =
        suggested.where((s) => !_skills.contains(s)).toList();
    if (newSkills.isEmpty) {
      _snack('All suggested skills are already in your list.');
      return;
    }
    final selected = List<bool>.filled(newSkills.length, true);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(
              20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                      color: AppTheme.neutral200,
                      borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.auto_awesome_rounded,
                        color: AppTheme.primary, size: 16),
                  ),
                  const SizedBox(width: 10),
                  const Text('AI Suggested Skills',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Text('Tap to deselect',
                      style: TextStyle(
                          fontSize: 12, color: AppTheme.neutral500)),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: newSkills.asMap().entries.map((e) {
                  final isSelected = selected[e.key];
                  return GestureDetector(
                    onTap: () => setSheetState(
                        () => selected[e.key] = !selected[e.key]),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primary.withValues(alpha: 0.1)
                            : const Color(0xFFF7F8FA),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? AppTheme.primary
                              : AppTheme.neutral300,
                        ),
                      ),
                      child: Text(
                        e.value,
                        style: TextStyle(
                          fontSize: 13,
                          color: isSelected
                              ? AppTheme.primary
                              : AppTheme.neutral500,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final toAdd = newSkills
                        .asMap()
                        .entries
                        .where((e) => selected[e.key])
                        .map((e) => e.value)
                        .toList();
                    setState(() => _skills.addAll(toAdd));
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text('Add Selected Skills'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _titleCtrl.dispose();
    _nameCtrl.dispose();
    _roleCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _locationCtrl.dispose();
    _linkedinCtrl.dispose();
    _githubCtrl.dispose();
    _summaryCtrl.dispose();
    _newSkillCtrl.dispose();
    super.dispose();
  }

  // ─── Build ────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.neutral800,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.existingResume != null ? 'Edit Resume' : 'Build Resume',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppTheme.neutral800,
              ),
            ),
            Text(
              _stepLabels[_tabController.index],
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.neutral500,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: _previewWithoutSave,
            icon: Icon(Icons.visibility_outlined, size: 17,
                color: AppTheme.primary),
            label: Text('Preview',
                style: TextStyle(
                    color: AppTheme.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFEEEFF3)),
        ),
      ),
      body: Column(
        children: [
          _buildStepIndicator(),
          Expanded(
            child: Form(
              key: _formKey,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildPersonalInfoTab(),
                  _buildSummaryTab(),
                  _buildExperienceTab(),
                  _buildEducationTab(),
                  _buildSkillsTab(),
                  _buildProjectsTab(),
                  _buildCertificationsTab(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  // ─── Step Indicator ────────────────────────────────────────────

  Widget _buildStepIndicator() {
    final current = _tabController.index;
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(_stepLabels.length * 2 - 1, (i) {
            if (i.isOdd) {
              final stepIndex = i ~/ 2;
              final isDone = stepIndex < current;
              return Container(
                width: 24,
                height: 2,
                decoration: BoxDecoration(
                  color: isDone ? AppTheme.primary : AppTheme.neutral200,
                  borderRadius: BorderRadius.circular(1),
                ),
              );
            }
            final stepIndex = i ~/ 2;
            final isDone = stepIndex < current;
            final isActive = stepIndex == current;
            return GestureDetector(
              onTap: () => _tabController.animateTo(stepIndex),
              child: SizedBox(
                width: 48,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: (isDone || isActive)
                            ? AppTheme.primary
                            : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: (isDone || isActive)
                              ? AppTheme.primary
                              : AppTheme.neutral300,
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: isDone
                            ? const Icon(Icons.check_rounded,
                                color: Colors.white, size: 16)
                            : Icon(
                                _stepIcons[stepIndex],
                                size: 15,
                                color: isActive
                                    ? Colors.white
                                    : AppTheme.neutral400,
                              ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _stepLabels[stepIndex],
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: isActive
                            ? FontWeight.w700
                            : FontWeight.normal,
                        color: isActive
                            ? AppTheme.primary
                            : isDone
                                ? AppTheme.neutral600
                                : AppTheme.neutral400,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  // ─── Bottom Bar ────────────────────────────────────────────────

  Widget _buildBottomBar() {
    final isLastTab = _tabController.index == 6;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEEEFF3))),
      ),
      child: SafeArea(
        child: isLastTab
            ? Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isSaving ? null : () => _save(andPreview: false),
                      icon: const Icon(Icons.save_outlined, size: 18),
                      label: const Text('Save'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.primary,
                        side: const BorderSide(color: AppTheme.primary),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _isSaving ? null : () => _save(andPreview: true),
                      icon: _isSaving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.picture_as_pdf_rounded, size: 18),
                      label: const Text('Save & Preview PDF'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        textStyle: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              )
            : Row(
                children: [
                  if (_tabController.index > 0)
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: OutlinedButton.icon(
                        onPressed: () {
                          final prev = _tabController.index - 1;
                          if (prev >= 0) _tabController.animateTo(prev);
                        },
                        icon: const Icon(Icons.arrow_back_rounded, size: 18),
                        label: const Text('Back'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.neutral600,
                          side: BorderSide(color: AppTheme.neutral300),
                          padding: const EdgeInsets.symmetric(
                              vertical: 14, horizontal: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        final next = _tabController.index + 1;
                        if (next < 7) _tabController.animateTo(next);
                      },
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      label: const Text('Next'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        textStyle: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // ─── Tabs ──────────────────────────────────────────────────────

  Widget _buildPersonalInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stepCard(
            icon: Icons.label_outline_rounded,
            title: 'Resume Title',
            child: _buildTextField(_titleCtrl, 'e.g. Software Engineer Resume'),
          ),
          const SizedBox(height: 14),
          _stepCard(
            icon: Icons.person_outline_rounded,
            title: 'Personal Information',
            child: Column(
              children: [
                _buildTextField(_nameCtrl, 'Full Name'),
                _buildTextField(_roleCtrl, 'Job Title / Role'),
                _buildTextField(_emailCtrl, 'Email',
                    keyboard: TextInputType.emailAddress),
                _buildTextField(_phoneCtrl, 'Phone Number',
                    keyboard: TextInputType.phone),
                _buildTextField(_locationCtrl, 'Location (City, Country)'),
                _buildTextField(_linkedinCtrl, 'LinkedIn URL'),
                _buildTextField(_githubCtrl, 'GitHub URL'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: _stepCard(
        icon: Icons.subject_rounded,
        title: 'Professional Summary',
        subtitle:
            'Write 2–3 sentences highlighting your experience, skills, and career goal.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _summaryCtrl,
              maxLines: 6,
              decoration: _inputDecoration('Your professional summary...'),
            ),
            const SizedBox(height: 12),
            _aiButton('summary', 'Generate with AI', _aiGenerateSummary),
          ],
        ),
      ),
    );
  }

  Widget _buildExperienceTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          ..._experiences.asMap().entries.map((e) {
            return _buildExperienceCard(e.key, e.value);
          }),
          _addButton('Add Experience', Icons.work_outline_rounded, () {
            setState(() => _experiences.add(Experience()));
          }),
        ],
      ),
    );
  }

  Widget _buildExperienceCard(int index, Experience exp) {
    final bulletControllers =
        exp.bullets.map((b) => TextEditingController(text: b)).toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEFF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.04),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              border: Border(
                  bottom: BorderSide(color: const Color(0xFFEEEFF3))),
            ),
            child: Row(
              children: [
                Icon(Icons.work_outline_rounded,
                    color: AppTheme.primary, size: 16),
                const SizedBox(width: 8),
                Text('Experience ${index + 1}',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primary,
                        fontSize: 13)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: Colors.redAccent, size: 19),
                  onPressed: () =>
                      setState(() => _experiences.removeAt(index)),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInlineField('Company', exp.company,
                    (v) => _experiences[index].company = v),
                _buildInlineField('Job Title / Role', exp.role,
                    (v) => _experiences[index].role = v),
                _buildInlineField('Start Date (e.g. Jan 2022)', exp.startDate,
                    (v) => _experiences[index].startDate = v),
                Row(
                  children: [
                    Expanded(
                      child: _buildInlineField(
                        'End Date',
                        exp.current ? 'Present' : exp.endDate,
                        (v) => _experiences[index].endDate = v,
                        enabled: !exp.current,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      children: [
                        Text('Current',
                            style: TextStyle(
                                fontSize: 11, color: AppTheme.neutral600)),
                        Switch(
                          value: exp.current,
                          activeColor: AppTheme.primary,
                          onChanged: (v) => setState(() {
                            _experiences[index].current = v;
                            if (v) _experiences[index].endDate = '';
                          }),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text('Responsibilities / Achievements',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.neutral700,
                        fontSize: 13)),
                const SizedBox(height: 8),
                ...exp.bullets.asMap().entries.map((e) {
                  final ctrl = bulletControllers[e.key];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Text('•',
                            style: TextStyle(
                                fontSize: 18, color: AppTheme.primary)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: ctrl,
                            decoration: _inputDecoration('Bullet point...'),
                            onChanged: (v) =>
                                _experiences[index].bullets[e.key] = v,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline_rounded,
                              color: Colors.redAccent, size: 18),
                          onPressed: () => setState(() =>
                              _experiences[index].bullets.removeAt(e.key)),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  );
                }),
                TextButton.icon(
                  onPressed: () => setState(
                      () => _experiences[index].bullets.add('')),
                  icon: const Icon(Icons.add_rounded, size: 15),
                  label: const Text('Add bullet',
                      style: TextStyle(fontSize: 13)),
                  style: TextButton.styleFrom(
                      foregroundColor: AppTheme.primary,
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact),
                ),
                const SizedBox(height: 6),
                _aiButton('bullets_$index', 'Suggest Bullets with AI',
                    () => _aiSuggestBullets(index)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEducationTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          ..._educations.asMap().entries.map((e) =>
              _buildEducationCard(e.key, e.value)),
          _addButton('Add Education', Icons.school_outlined, () {
            setState(() => _educations.add(Education()));
          }),
        ],
      ),
    );
  }

  Widget _buildEducationCard(int index, Education edu) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEFF3)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.04),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              border: Border(
                  bottom: BorderSide(color: const Color(0xFFEEEFF3))),
            ),
            child: Row(
              children: [
                Icon(Icons.school_outlined, color: AppTheme.primary, size: 16),
                const SizedBox(width: 8),
                Text('Education ${index + 1}',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primary,
                        fontSize: 13)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: Colors.redAccent, size: 19),
                  onPressed: () =>
                      setState(() => _educations.removeAt(index)),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                _buildInlineField('Institution / University', edu.institution,
                    (v) => _educations[index].institution = v),
                _buildInlineField('Degree (e.g. B.Tech)', edu.degree,
                    (v) => _educations[index].degree = v),
                _buildInlineField('Field of Study', edu.field,
                    (v) => _educations[index].field = v),
                Row(
                  children: [
                    Expanded(
                      child: _buildInlineField('Start Year', edu.startYear,
                          (v) => _educations[index].startYear = v),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildInlineField('End Year', edu.endYear,
                          (v) => _educations[index].endYear = v),
                    ),
                  ],
                ),
                _buildInlineField(
                    'GPA / Percentage (optional)',
                    edu.gpa,
                    (v) => _educations[index].gpa = v),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: _stepCard(
        icon: Icons.build_outlined,
        title: 'Skills',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _newSkillCtrl,
                    decoration: _inputDecoration('Add a skill (e.g. Flutter)'),
                    onFieldSubmitted: _addSkill,
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () => _addSkill(_newSkillCtrl.text),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _aiButton(
                'skills', 'Suggest Skills with AI', _aiSuggestSkills),
            const SizedBox(height: 16),
            if (_skills.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text('No skills added yet.',
                      style: TextStyle(color: AppTheme.neutral400)),
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _skills
                    .map((s) => Chip(
                          label: Text(s),
                          deleteIcon: const Icon(Icons.close_rounded, size: 15),
                          onDeleted: () =>
                              setState(() => _skills.remove(s)),
                          backgroundColor:
                              AppTheme.primary.withValues(alpha: 0.08),
                          labelStyle: TextStyle(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.w500,
                              fontSize: 13),
                          side: BorderSide(
                              color: AppTheme.primary.withValues(alpha: 0.3)),
                          visualDensity: VisualDensity.compact,
                        ))
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }

  void _addSkill(String value) {
    final skill = value.trim();
    if (skill.isNotEmpty && !_skills.contains(skill)) {
      setState(() {
        _skills.add(skill);
        _newSkillCtrl.clear();
      });
    }
  }

  Widget _buildProjectsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          ..._projects.asMap().entries.map((e) =>
              _buildProjectCard(e.key, e.value)),
          _addButton('Add Project', Icons.rocket_launch_outlined, () {
            setState(() => _projects.add(Project()));
          }),
        ],
      ),
    );
  }

  Widget _buildProjectCard(int index, Project proj) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEFF3)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.04),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              border: Border(
                  bottom: BorderSide(color: const Color(0xFFEEEFF3))),
            ),
            child: Row(
              children: [
                Icon(Icons.rocket_launch_outlined,
                    color: AppTheme.primary, size: 16),
                const SizedBox(width: 8),
                Text('Project ${index + 1}',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primary,
                        fontSize: 13)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: Colors.redAccent, size: 19),
                  onPressed: () => setState(() => _projects.removeAt(index)),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInlineField('Project Name', proj.name,
                    (v) => _projects[index].name = v),
                _buildInlineField(
                    'Tech Stack (e.g. Flutter, Node.js)',
                    proj.techStack,
                    (v) => _projects[index].techStack = v),
                _buildInlineField('Description', proj.description,
                    (v) => _projects[index].description = v,
                    maxLines: 3),
                const SizedBox(height: 4),
                _aiButton('projDesc_$index', 'Generate Description with AI',
                    () => _aiGenerateProjectDesc(index)),
                const SizedBox(height: 10),
                _buildInlineField('Link (GitHub / live URL)', proj.link,
                    (v) => _projects[index].link = v),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCertificationsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          ..._certifications.asMap().entries.map((e) =>
              _buildCertCard(e.key, e.value)),
          _addButton('Add Certification', Icons.workspace_premium_outlined,
              () {
            setState(() => _certifications.add(Certification()));
          }),
        ],
      ),
    );
  }

  Widget _buildCertCard(int index, Certification cert) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEFF3)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.04),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              border: Border(
                  bottom: BorderSide(color: const Color(0xFFEEEFF3))),
            ),
            child: Row(
              children: [
                Icon(Icons.workspace_premium_outlined,
                    color: AppTheme.primary, size: 16),
                const SizedBox(width: 8),
                Text('Certification ${index + 1}',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primary,
                        fontSize: 13)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: Colors.redAccent, size: 19),
                  onPressed: () =>
                      setState(() => _certifications.removeAt(index)),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                _buildInlineField('Certificate Name', cert.name,
                    (v) => _certifications[index].name = v),
                _buildInlineField(
                    'Issuer (e.g. Google, Coursera)',
                    cert.issuer,
                    (v) => _certifications[index].issuer = v),
                _buildInlineField('Date (e.g. Aug 2023)', cert.date,
                    (v) => _certifications[index].date = v),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Helpers ──────────────────────────────────────────────────

  Widget _stepCard({
    required IconData icon,
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEFF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.04),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              border: Border(
                  bottom: BorderSide(color: const Color(0xFFEEEFF3))),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: AppTheme.primary, size: 16),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.neutral800)),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(subtitle,
                            style: TextStyle(
                                fontSize: 12, color: AppTheme.neutral500)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController ctrl,
    String hint, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: ctrl,
        keyboardType: keyboard,
        decoration: _inputDecoration(hint),
      ),
    );
  }

  Widget _buildInlineField(
    String hint,
    String initialValue,
    void Function(String) onChanged, {
    int maxLines = 1,
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        initialValue: initialValue,
        maxLines: maxLines,
        enabled: enabled,
        decoration: _inputDecoration(hint),
        onChanged: onChanged,
      ),
    );
  }

  Widget _addButton(String label, IconData icon, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 18),
          label: Text(label),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppTheme.primary,
            side: const BorderSide(color: AppTheme.primary),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: AppTheme.neutral400, fontSize: 14),
      filled: true,
      fillColor: const Color(0xFFF7F8FA),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: AppTheme.neutral200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: AppTheme.neutral200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: AppTheme.neutral200),
      ),
    );
  }
}
