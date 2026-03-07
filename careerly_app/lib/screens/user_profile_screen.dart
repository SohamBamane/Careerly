import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  bool isLoading = true;
  Map<String, dynamic>? userProfile;
  Map<String, dynamic>? userStats;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final results = await Future.wait([
        ApiService.getUserProfile(),
        ApiService.getUserStats(),
      ]);
      if (mounted) {
        setState(() {
          userProfile = results[0];
          userStats = results[1];
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  String _fmtDate(String? d) {
    if (d == null) return '—';
    try {
      final dt = DateTime.parse(d);
      const mo = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      return '${mo[dt.month - 1]} ${dt.day}, ${dt.year}';
    } catch (_) { return '—'; }
  }

  int _int(dynamic v) {
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  double _dbl(dynamic v) {
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v.replaceAll('%','').trim()) ?? 0;
    return 0;
  }

  Uint8List _b64(String uri) {
    final s = uri.contains(',') ? uri.split(',').last : uri;
    return base64Decode(s);
  }

  Future<void> _pickPhoto() async {
    try {
      final f = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80, maxWidth: 500, maxHeight: 500);
      if (f != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Uploading...')));
        final res = await ApiService.uploadProfilePhoto(f.path);
        if (mounted && res?['user'] != null) {
          setState(() => userProfile?['profilePhoto'] = res!['user']['profilePhoto']);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Photo updated!')));
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final c = _Colors(isDark);

    return Scaffold(
      backgroundColor: c.bg,
      body: isLoading
          ? Center(child: CircularProgressIndicator(color: c.violet))
          : RefreshIndicator(
              onRefresh: _loadUserData,
              color: c.violet,
              backgroundColor: c.surface,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    _hero(c, isDark),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _statsRow(c),
                          const SizedBox(height: 28),
                          _strengthCard(c, isDark),
                          const SizedBox(height: 28),
                          _achievementsGrid(c),
                          const SizedBox(height: 28),
                          _accountCard(c),
                          const SizedBox(height: 48),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━  HERO  ━━━━━━━━━━━━━━━━━━━━━━━━━━

  Widget _hero(_Colors c, bool isDark) {
    final name  = userProfile?['name'] ?? 'User';
    final email = userProfile?['email'] ?? '';
    final init  = name.isNotEmpty ? name[0].toUpperCase() : 'U';

    return SizedBox(
      height: 290,
      width: double.infinity,
      child: Stack(
        children: [
          // ── background ──────────────────────────
          Positioned.fill(
            child: Stack(
              children: [
                Container(color: c.bg),
                // blob left
                Positioned(
                  top: -60, left: -50,
                  child: _blob(220, c.violet.withValues(alpha: isDark ? 0.35 : 0.18)),
                ),
                // blob right
                Positioned(
                  top: 30, right: -40,
                  child: _blob(170, c.pink.withValues(alpha: isDark ? 0.30 : 0.15)),
                ),
                // blur
                BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 48, sigmaY: 48),
                  child: Container(color: const Color.fromARGB(0, 26, 200, 26)),
                ),
              ],
            ),
          ),

          // ── content ─────────────────────────────
          SafeArea(
            child: Column(
              children: [
                // top bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'profile',
                        style: TextStyle(
                          color: c.muted,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                        ),
                      ),
                      GestureDetector(
                        onTap: _loadUserData,
                        child: Container(
                          width: 34, height: 34,
                          decoration: BoxDecoration(
                            color: c.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: c.border),
                          ),
                          child: Icon(Icons.refresh_rounded, size: 17, color: c.muted),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // avatar
                GestureDetector(
                  onTap: _pickPhoto,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // outer glow (dark only)
                      if (isDark)
                        Container(
                          width: 108, height: 108,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(color: c.violet.withValues(alpha: 0.45), blurRadius: 28, spreadRadius: 2),
                              BoxShadow(color: c.pink.withValues(alpha: 0.25), blurRadius: 48, spreadRadius: 6),
                            ],
                          ),
                        ),
                      // gradient ring
                      Container(
                        width: 100, height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [c.pink, c.violet, c.cyan],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        padding: const EdgeInsets.all(3),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: c.bg,
                          ),
                          padding: const EdgeInsets.all(2),
                          child: ClipOval(
                            child: userProfile?['profilePhoto'] != null
                                ? Image.memory(_b64(userProfile!['profilePhoto']), fit: BoxFit.cover, width: 86, height: 86)
                                : Container(
                                    width: 86, height: 86,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: [c.violet, c.pink],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(init, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: Colors.white)),
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      // camera dot
                      Positioned(
                        bottom: 2, right: 2,
                        child: Container(
                          width: 26, height: 26,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(colors: [c.pink, c.violet]),
                            border: Border.all(color: c.bg, width: 2),
                          ),
                          child: const Icon(Icons.camera_alt_rounded, size: 12, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                Text(
                  name,
                  style: TextStyle(
                    color: c.text,
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: TextStyle(color: c.muted, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _blob(double size, Color color) => Container(
    width: size, height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(colors: [color, Colors.transparent]),
    ),
  );

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━  STATS  ━━━━━━━━━━━━━━━━━━━━━━━━━━

  Widget _statsRow(_Colors c) {
    final roadmaps = _int(userStats?['totalRoadmaps']);
    final skills   = _int(userStats?['completedSkills']);
    final rate     = _dbl(userStats?['skillsCompletionRate']);
    return Row(
      children: [
        _statBox('$roadmaps', 'Roadmaps',  c.violet, c),
        const SizedBox(width: 10),
        _statBox('$skills',   'Skills',    c.pink,   c),
        const SizedBox(width: 10),
        _statBox('${rate.toStringAsFixed(0)}%', 'Progress', c.cyan, c),
      ],
    );
  }

  Widget _statBox(String val, String lbl, Color accent, _Colors c) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: accent.withValues(alpha: 0.25), width: 1.5),
          boxShadow: [
            BoxShadow(color: accent.withValues(alpha: 0.07), blurRadius: 16, spreadRadius: 0),
          ],
        ),
        child: Column(
          children: [
            Text(val, style: TextStyle(color: accent, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5, height: 1)),
            const SizedBox(height: 5),
            Text(lbl, style: TextStyle(color: c.muted, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.3)),
          ],
        ),
      ),
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━  STRENGTH  ━━━━━━━━━━━━━━━━━━━━━━━━

  Widget _strengthCard(_Colors c, bool isDark) {
    int score = 20;
    final done = <String>[];
    final todo = <String>[];
    done.add('Account created');
    final rm = _int(userStats?['totalRoadmaps']);
    if (rm  > 0)  { score += 25; done.add('Roadmap created'); } else todo.add('Create a roadmap');
    final sk = _int(userStats?['completedSkills']);
    if (sk  >= 1) { score += 20; done.add('First skill done'); } else todo.add('Complete 1 skill');
    if (sk  >= 3) { score += 15; done.add('3 skills done'); }    else todo.add('3 skills done');
    final rt = _dbl(userStats?['skillsCompletionRate'] ?? 0);
    if (rt  >= 50){ score += 20; done.add('50% progress'); }     else todo.add('Reach 50%');

    final barColor = score >= 80 ? c.green : score >= 60 ? c.cyan : score >= 40 ? c.amber : c.pink;

    return _card(
      c,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _sectionLabel('Strength', c),
              const Spacer(),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '$score',
                      style: TextStyle(color: barColor, fontSize: 36, fontWeight: FontWeight.w800, letterSpacing: -1.5, height: 1),
                    ),
                    TextSpan(
                      text: ' / 100',
                      style: TextStyle(color: c.muted, fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: score / 100,
              minHeight: 8,
              backgroundColor: c.border,
              valueColor: AlwaysStoppedAnimation(barColor),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ...done.map((t) => _chip(t, c.green, true,  c)),
              ...todo.map((t) => _chip(t, c.muted, false, c)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(String text, Color color, bool done, _Colors c) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: done ? color.withValues(alpha: 0.12) : c.border.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: done ? color.withValues(alpha: 0.3) : c.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(done ? Icons.check_rounded : Icons.add_rounded, size: 11, color: color),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(color: done ? color : c.muted, fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━  ACHIEVEMENTS  ━━━━━━━━━━━━━━━━━━━━

  Widget _achievementsGrid(_Colors c) {
    if (userStats == null) return const SizedBox.shrink();
    final rm = _int(userStats!['totalRoadmaps']);
    final sk = _int(userStats!['completedSkills']);
    final rt = _dbl(userStats!['skillsCompletionRate']);

    final list = [
      {'icon': Icons.flag_rounded,          'title': 'First Steps',  'sub': '1 roadmap',  'ok': rm >= 1},
      {'icon': Icons.check_circle_rounded,  'title': 'Skill Master', 'sub': '1 skill',    'ok': sk >= 1},
      {'icon': Icons.star_rounded,          'title': '5-Skill Club', 'sub': '5 skills',   'ok': sk >= 5},
      {'icon': Icons.bolt_rounded,          'title': 'Halfway',      'sub': '50%',         'ok': rt >= 50},
      {'icon': Icons.emoji_events_rounded,  'title': 'Finisher',     'sub': '100%',        'ok': rt >= 100},
      {'icon': Icons.auto_awesome_rounded,  'title': '10 Skills',    'sub': '10 skills',  'ok': sk >= 10},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Achievements', c),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.9,
          ),
          itemCount: list.length,
          itemBuilder: (_, i) {
            final a        = list[i];
            final unlocked = a['ok'] as bool;
            return Container(
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: unlocked ? c.amber.withValues(alpha: 0.4) : c.border,
                  width: 1.5,
                ),
                boxShadow: unlocked
                    ? [BoxShadow(color: c.amber.withValues(alpha: 0.08), blurRadius: 14)]
                    : [],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: unlocked
                          ? const LinearGradient(
                              colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: unlocked ? null : c.border,
                    ),
                    child: Icon(
                      unlocked ? a['icon'] as IconData : Icons.lock_outline_rounded,
                      size: 20,
                      color: unlocked ? Colors.white : c.muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      a['title'] as String,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: unlocked ? c.text : c.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    a['sub'] as String,
                    style: TextStyle(
                      color: unlocked ? c.amber.withValues(alpha: 0.85) : c.muted.withValues(alpha: 0.5),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━  ACCOUNT  ━━━━━━━━━━━━━━━━━━━━━━━━━

  Widget _accountCard(_Colors c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Account', c),
        const SizedBox(height: 12),
        _card(
          c,
          child: Column(
            children: [
              _row(Icons.alternate_email_rounded, 'Email',        userProfile?['email'] ?? '—',         c),
              _sep(c),
              _row(Icons.calendar_today_rounded,  'Member since', _fmtDate(userProfile?['createdAt']),  c),
              _sep(c),
              _row(Icons.history_rounded,         'Last updated', _fmtDate(userProfile?['updatedAt']),  c),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(IconData icon, String label, String value, _Colors c) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: c.violet.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: c.violet),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: c.muted,  fontSize: 11, fontWeight: FontWeight.w500)),
              const SizedBox(height: 2),
              Text(value, style: TextStyle(color: c.text,   fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sep(_Colors c) => Container(height: 1, color: c.border);

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━  HELPERS  ━━━━━━━━━━━━━━━━━━━━━━━━━

  Widget _card(_Colors c, {required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.border),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 2)),
        ],
      ),
      child: child,
    );
  }

  Widget _sectionLabel(String text, _Colors c) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(color: c.muted, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.5),
    );
  }
}

// ━━━━━━━━━━━━━━━━━━━━━━━━━━  THEME COLORS  ━━━━━━━━━━━━━━━━━━━━━━

class _Colors {
  final bool isDark;
  const _Colors(this.isDark);

  // backgrounds
  Color get bg      => isDark ? const Color(0xFF09090B) : const Color(0xFFF5F5F7);
  Color get surface => isDark ? const Color(0xFF18181B) : const Color(0xFFFFFFFF);
  Color get border  => isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);

  // text
  Color get text  => isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
  Color get muted => isDark ? const Color(0xFF71717A) : const Color(0xFF71717A);

  // accents — vivid in light, softer/brighter in dark
  Color get violet => isDark ? const Color(0xFFA78BFA) : const Color(0xFF7C3AED);
  Color get pink   => isDark ? const Color(0xFFF472B6) : const Color(0xFFDB2777);
  Color get cyan   => isDark ? const Color(0xFF22D3EE) : const Color(0xFF0891B2);
  Color get green  => isDark ? const Color(0xFF34D399) : const Color(0xFF059669);
  Color get amber  => isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706);
}
