import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/resume_model.dart';
import '../theme/app_theme.dart';

// ─── Template definitions ────────────────────────────────────────

enum ResumeTemplateType { classic, modern, executive, branded, sidebar, elegant, boldHero, cleanPro }

class ResumeTemplateInfo {
  final ResumeTemplateType type;
  final String name;
  final String description;
  final Color previewColor;
  final IconData icon;

  const ResumeTemplateInfo({
    required this.type,
    required this.name,
    required this.description,
    required this.previewColor,
    required this.icon,
  });
}

const _templates = [
  ResumeTemplateInfo(
    type: ResumeTemplateType.classic,
    name: 'Classic',
    description: 'Clean & minimal\nGreyscale, centered',
    previewColor: Color(0xFF374151),
    icon: Icons.article_outlined,
  ),
  ResumeTemplateInfo(
    type: ResumeTemplateType.modern,
    name: 'Modern',
    description: 'Navy accent on\nsection headers',
    previewColor: Color(0xFF1E3A5F),
    icon: Icons.style_outlined,
  ),
  ResumeTemplateInfo(
    type: ResumeTemplateType.executive,
    name: 'Executive',
    description: 'Bold header bar\nCompact & formal',
    previewColor: Color(0xFF1C1C1E),
    icon: Icons.business_center_outlined,
  ),
  ResumeTemplateInfo(
    type: ResumeTemplateType.branded,
    name: 'Branded',
    description: 'Wine/magenta\naccent color',
    previewColor: Color(0xFF7B1E4A),
    icon: Icons.palette_outlined,
  ),
  ResumeTemplateInfo(
    type: ResumeTemplateType.sidebar,
    name: 'Sidebar',
    description: 'Teal sidebar\nBest for 1 page',
    previewColor: Color(0xFF1A7A6E),
    icon: Icons.view_sidebar_outlined,
  ),
  ResumeTemplateInfo(
    type: ResumeTemplateType.elegant,
    name: 'Elegant',
    description: 'Serif fonts\nGold accents',
    previewColor: Color(0xFF926B3A),
    icon: Icons.auto_stories_outlined,
  ),
  ResumeTemplateInfo(
    type: ResumeTemplateType.boldHero,
    name: 'Bold Hero',
    description: 'Coral hero\nBold & vibrant',
    previewColor: Color(0xFFC0392B),
    icon: Icons.local_fire_department_outlined,
  ),
  ResumeTemplateInfo(
    type: ResumeTemplateType.cleanPro,
    name: 'Clean Pro',
    description: 'Steel blue\nMinimalist',
    previewColor: Color(0xFF3B6FA0),
    icon: Icons.space_bar_outlined,
  ),
];

// ─── Screen ──────────────────────────────────────────────────────

class ResumePreviewScreen extends StatefulWidget {
  final Resume resume;

  const ResumePreviewScreen({super.key, required this.resume});

  @override
  State<ResumePreviewScreen> createState() => _ResumePreviewScreenState();
}

class _ResumePreviewScreenState extends State<ResumePreviewScreen> {
  ResumeTemplateType _selected = ResumeTemplateType.classic;

  // Used to force PdfPreview to rebuild when template changes
  Key _pdfKey = UniqueKey();

  void _selectTemplate(ResumeTemplateType type) {
    if (type == _selected) return;
    setState(() {
      _selected = type;
      _pdfKey = UniqueKey();
    });
  }

  Future<Uint8List> _buildBytes(PdfPageFormat _) async {
    final doc = await _buildDoc(_selected, widget.resume);
    return doc.save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.neutral800,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.resume.title.isNotEmpty
                  ? widget.resume.title
                  : 'Resume Preview',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppTheme.neutral800,
              ),
            ),
            if (widget.resume.personalInfo.name.isNotEmpty)
              Text(
                widget.resume.personalInfo.name,
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.neutral500,
                  fontWeight: FontWeight.normal,
                ),
              ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFEEEFF3)),
        ),
      ),
      body: Column(
        children: [
          _buildTemplateSelector(),
          Expanded(
            child: PdfPreview(
              key: _pdfKey,
              build: _buildBytes,
              canChangePageFormat: false,
              canChangeOrientation: false,
              canDebug: false,
              allowPrinting: true,
              allowSharing: true,
              pdfFileName:
                  '${widget.resume.personalInfo.name.isNotEmpty ? widget.resume.personalInfo.name.replaceAll(' ', '_') : 'resume'}_resume.pdf',
              actions: const [],
              initialPageFormat: PdfPageFormat.a4,
            ),
          ),
        ],
      ),
    );
  }

  // ── Template selector strip ───────────────────────────────────

  Widget _buildTemplateSelector() {
    return Container(
      color: Colors.white,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(Icons.palette_outlined,
                    color: AppTheme.primary, size: 14),
              ),
              const SizedBox(width: 8),
              Text(
                'Choose Template',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.neutral700,
                ),
              ),
              const Spacer(),
              Text(
                '${_templates.length} styles',
                style: TextStyle(fontSize: 11, color: AppTheme.neutral400),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _templates.map((t) => _buildTemplateCard(t)).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTemplateCard(ResumeTemplateInfo info) {
    final isSelected = _selected == info.type;
    return GestureDetector(
      onTap: () => _selectTemplate(info.type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected
              ? info.previewColor.withValues(alpha: 0.08)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? info.previewColor : AppTheme.neutral200,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: info.previewColor.withValues(alpha: 0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Color dot
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: info.previewColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            // Icon
            Icon(
              info.icon,
              size: 15,
              color: isSelected ? info.previewColor : AppTheme.neutral500,
            ),
            const SizedBox(width: 6),
            // Text
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  info.name,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? info.previewColor : AppTheme.neutral700,
                  ),
                ),
                Text(
                  info.description.split('\n').first,
                  style: TextStyle(
                    fontSize: 9.5,
                    color: isSelected
                        ? info.previewColor.withValues(alpha: 0.7)
                        : AppTheme.neutral400,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── PDF Builder dispatcher ───────────────────────────────────────

Future<pw.Document> _buildDoc(ResumeTemplateType type, Resume resume) async {
  switch (type) {
    case ResumeTemplateType.classic:
      return _buildClassicTemplate(resume);
    case ResumeTemplateType.modern:
      return _buildModernTemplate(resume);
    case ResumeTemplateType.executive:
      return _buildExecutiveTemplate(resume);
    case ResumeTemplateType.branded:
      return _buildBrandedTemplate(resume);
    case ResumeTemplateType.sidebar:
      return _buildSidebarTemplate(resume);
    case ResumeTemplateType.elegant:
      return _buildElegantTemplate(resume);
    case ResumeTemplateType.boldHero:
      return _buildBoldHeroTemplate(resume);
    case ResumeTemplateType.cleanPro:
      return _buildCleanProTemplate(resume);
  }
}

// ─── Shared helpers ───────────────────────────────────────────────

String _dateRange(Experience exp) {
  if (exp.current) return '${exp.startDate} – Present';
  if (exp.startDate.isNotEmpty || exp.endDate.isNotEmpty) {
    return '${exp.startDate} – ${exp.endDate}';
  }
  return '';
}

String _contactLine(PersonalInfo info) {
  return [info.email, info.phone, info.location, info.linkedin, info.github]
      .where((s) => s.isNotEmpty)
      .join('  |  ');
}

// ─────────────────────────────────────────────────────────────────
// TEMPLATE 1 — CLASSIC
// Clean, minimal, centered header, greyscale
// ─────────────────────────────────────────────────────────────────
Future<pw.Document> _buildClassicTemplate(Resume resume) async {
  final doc = pw.Document();
  final fontBold = pw.Font.helveticaBold();
  final fontNormal = pw.Font.helvetica();
  final fontOblique = pw.Font.helveticaOblique();

  const black = PdfColors.black;
  const grey700 = PdfColor.fromInt(0xFF374151);
  const grey500 = PdfColor.fromInt(0xFF6B7280);
  const dividerColor = PdfColor.fromInt(0xFFD1D5DB);

  final nameStyle = pw.TextStyle(font: fontBold, fontSize: 22, color: black);
  final roleStyle = pw.TextStyle(font: fontNormal, fontSize: 13, color: grey700);
  final contactStyle = pw.TextStyle(font: fontNormal, fontSize: 10, color: grey700);
  final sectionStyle = pw.TextStyle(font: fontBold, fontSize: 11, color: black, letterSpacing: 1.2);
  final jobTitleStyle = pw.TextStyle(font: fontBold, fontSize: 10.5, color: black);
  final companyStyle = pw.TextStyle(font: fontOblique, fontSize: 10, color: grey700);
  final dateStyle = pw.TextStyle(font: fontNormal, fontSize: 10, color: grey500);
  final bodyStyle = pw.TextStyle(font: fontNormal, fontSize: 10, color: grey700, lineSpacing: 2);

  pw.Widget divider() => pw.Container(
        margin: const pw.EdgeInsets.symmetric(vertical: 5),
        height: 0.5,
        color: dividerColor,
      );

  pw.Widget section(String title) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(height: 12),
          pw.Text(title.toUpperCase(), style: sectionStyle),
          divider(),
        ],
      );

  final info = resume.personalInfo;
  final contactTxt = _contactLine(info);

  final content = <pw.Widget>[
    pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
      if (info.name.isNotEmpty) pw.Text(info.name, style: nameStyle),
      if (info.role.isNotEmpty) ...[
        pw.SizedBox(height: 3),
        pw.Text(info.role, style: roleStyle),
      ],
      if (contactTxt.isNotEmpty) ...[
        pw.SizedBox(height: 4),
        pw.Text(contactTxt, style: contactStyle, textAlign: pw.TextAlign.center),
      ],
    ]),
  ];

  _appendCommonSections(content, resume, section, jobTitleStyle, companyStyle, dateStyle, bodyStyle);

  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.symmetric(horizontal: 36, vertical: 32),
    build: (_) => content,
  ));
  return doc;
}

// ─────────────────────────────────────────────────────────────────
// TEMPLATE 2 — MODERN
// Navy blue accents, left-aligned header, bordered section titles
// ─────────────────────────────────────────────────────────────────
Future<pw.Document> _buildModernTemplate(Resume resume) async {
  final doc = pw.Document();
  final fontBold = pw.Font.helveticaBold();
  final fontNormal = pw.Font.helvetica();
  final fontOblique = pw.Font.helveticaOblique();

  const navy = PdfColor.fromInt(0xFF1E3A5F);
  const navyLight = PdfColor.fromInt(0xFF2D5A8E);
  const black = PdfColors.black;
  const grey700 = PdfColor.fromInt(0xFF374151);
  const grey500 = PdfColor.fromInt(0xFF6B7280);

  final nameStyle = pw.TextStyle(font: fontBold, fontSize: 24, color: navy);
  final roleStyle = pw.TextStyle(font: fontNormal, fontSize: 12, color: navyLight);
  final contactStyle = pw.TextStyle(font: fontNormal, fontSize: 10, color: grey700);
  final sectionStyle = pw.TextStyle(font: fontBold, fontSize: 11, color: navy, letterSpacing: 0.8);
  final jobTitleStyle = pw.TextStyle(font: fontBold, fontSize: 10.5, color: black);
  final companyStyle = pw.TextStyle(font: fontOblique, fontSize: 10, color: grey700);
  final dateStyle = pw.TextStyle(font: fontNormal, fontSize: 10, color: grey500);
  final bodyStyle = pw.TextStyle(font: fontNormal, fontSize: 10, color: grey700, lineSpacing: 2);

  pw.Widget section(String title) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(height: 14),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              // Colored left bar
              pw.Container(width: 4, height: 14, color: navy),
              pw.SizedBox(width: 8),
              pw.Text(title.toUpperCase(), style: sectionStyle),
            ],
          ),
          pw.SizedBox(height: 4),
          pw.Container(height: 0.5, color: const PdfColor.fromInt(0xFFBFD4F0)),
        ],
      );

  final info = resume.personalInfo;
  final contactTxt = _contactLine(info);

  final content = <pw.Widget>[
    // Left-aligned header with bottom accent line
    pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
      if (info.name.isNotEmpty) pw.Text(info.name, style: nameStyle),
      if (info.role.isNotEmpty) ...[
        pw.SizedBox(height: 2),
        pw.Text(info.role, style: roleStyle),
      ],
      if (contactTxt.isNotEmpty) ...[
        pw.SizedBox(height: 5),
        pw.Text(contactTxt, style: contactStyle),
      ],
      pw.SizedBox(height: 6),
      pw.Container(height: 2, color: navy),
    ]),
  ];

  _appendCommonSections(content, resume, section, jobTitleStyle, companyStyle, dateStyle, bodyStyle);

  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.symmetric(horizontal: 36, vertical: 32),
    build: (_) => content,
  ));
  return doc;
}

// ─────────────────────────────────────────────────────────────────
// TEMPLATE 3 — EXECUTIVE
// Dark banner header, bold/charcoal theme, formal and compact
// ─────────────────────────────────────────────────────────────────
Future<pw.Document> _buildExecutiveTemplate(Resume resume) async {
  final doc = pw.Document();
  final fontBold = pw.Font.helveticaBold();
  final fontNormal = pw.Font.helvetica();
  final fontOblique = pw.Font.helveticaOblique();

  const charcoal = PdfColor.fromInt(0xFF1C1C1E);
  const charcoalLight = PdfColor.fromInt(0xFF3A3A3C);
  const grey700 = PdfColor.fromInt(0xFF374151);
  const grey500 = PdfColor.fromInt(0xFF6B7280);
  const white = PdfColors.white;

  final nameStyle = pw.TextStyle(font: fontBold, fontSize: 20, color: white);
  final roleStyle = pw.TextStyle(font: fontNormal, fontSize: 11, color: const PdfColor.fromInt(0xFFE0E0E0));
  final contactStyleBanner = pw.TextStyle(font: fontNormal, fontSize: 9.5, color: const PdfColor.fromInt(0xFFCCCCCC));
  final sectionStyle = pw.TextStyle(font: fontBold, fontSize: 10.5, color: charcoal, letterSpacing: 1.5);
  final jobTitleStyle = pw.TextStyle(font: fontBold, fontSize: 10.5, color: charcoal);
  final companyStyle = pw.TextStyle(font: fontOblique, fontSize: 10, color: charcoalLight);
  final dateStyle = pw.TextStyle(font: fontNormal, fontSize: 10, color: grey500);
  final bodyStyle = pw.TextStyle(font: fontNormal, fontSize: 10, color: grey700, lineSpacing: 2);

  pw.Widget section(String title) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(height: 14),
          pw.Text('◆  ${title.toUpperCase()}', style: sectionStyle),
          pw.Container(margin: const pw.EdgeInsets.only(top: 3), height: 1, color: charcoal),
        ],
      );

  final info = resume.personalInfo;
  final contactTxt = _contactLine(info);

  final content = <pw.Widget>[
    // Dark banner header
    pw.Container(
      color: charcoal,
      padding: const pw.EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          if (info.name.isNotEmpty) pw.Text(info.name, style: nameStyle),
          if (info.role.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(info.role, style: roleStyle),
          ],
          if (contactTxt.isNotEmpty) ...[
            pw.SizedBox(height: 6),
            pw.Text(contactTxt, style: contactStyleBanner),
          ],
        ],
      ),
    ),
  ];

  _appendCommonSections(content, resume, section, jobTitleStyle, companyStyle, dateStyle, bodyStyle);

  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.only(left: 0, right: 0, top: 0, bottom: 32),
    build: (_) => content,
    header: (_) => pw.SizedBox(height: 0),
  ));
  return doc;
}

// ─────────────────────────────────────────────────────────────────
// TEMPLATE 4 — BRANDED
// Wine/magenta color matching Careerly theme
// ─────────────────────────────────────────────────────────────────
Future<pw.Document> _buildBrandedTemplate(Resume resume) async {
  final doc = pw.Document();
  final fontBold = pw.Font.helveticaBold();
  final fontNormal = pw.Font.helvetica();
  final fontOblique = pw.Font.helveticaOblique();

  const wine = PdfColor.fromInt(0xFF7B1E4A);
  const wineLight = PdfColor.fromInt(0xFF9B2D5B);
  const black = PdfColors.black;
  const grey700 = PdfColor.fromInt(0xFF374151);
  const grey500 = PdfColor.fromInt(0xFF6B7280);
  const accent50 = PdfColor.fromInt(0xFFF9F0F4); // very light wine tint

  final nameStyle = pw.TextStyle(font: fontBold, fontSize: 22, color: wine);
  final roleStyle = pw.TextStyle(font: fontNormal, fontSize: 12, color: wineLight);
  final contactStyle = pw.TextStyle(font: fontNormal, fontSize: 10, color: grey700);
  final sectionStyle = pw.TextStyle(font: fontBold, fontSize: 11, color: wine, letterSpacing: 0.8);
  final jobTitleStyle = pw.TextStyle(font: fontBold, fontSize: 10.5, color: black);
  final companyStyle = pw.TextStyle(font: fontOblique, fontSize: 10, color: grey700);
  final dateStyle = pw.TextStyle(font: fontNormal, fontSize: 10, color: grey500);
  final bodyStyle = pw.TextStyle(font: fontNormal, fontSize: 10, color: grey700, lineSpacing: 2);

  pw.Widget section(String title) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(height: 14),
          pw.Container(
            color: accent50,
            padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: pw.Text(title.toUpperCase(), style: sectionStyle),
          ),
          pw.Container(height: 2, color: wine),
        ],
      );

  final info = resume.personalInfo;
  final contactTxt = _contactLine(info);

  final content = <pw.Widget>[
    pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
      if (info.name.isNotEmpty) pw.Text(info.name, style: nameStyle),
      pw.Container(margin: const pw.EdgeInsets.symmetric(vertical: 4), height: 2, width: 60, color: wine),
      if (info.role.isNotEmpty) pw.Text(info.role, style: roleStyle),
      if (contactTxt.isNotEmpty) ...[
        pw.SizedBox(height: 5),
        pw.Text(contactTxt, style: contactStyle, textAlign: pw.TextAlign.center),
      ],
    ]),
  ];

  _appendCommonSections(content, resume, section, jobTitleStyle, companyStyle, dateStyle, bodyStyle);

  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.symmetric(horizontal: 36, vertical: 32),
    build: (_) => content,
  ));
  return doc;
}

// ─────────────────────────────────────────────────────────────────
// TEMPLATE 5 — SIDEBAR
// Teal left column + white right column. Best for 1-page resumes.
// ─────────────────────────────────────────────────────────────────
Future<pw.Document> _buildSidebarTemplate(Resume resume) async {
  final doc = pw.Document();
  final fontBold = pw.Font.helveticaBold();
  final fontNormal = pw.Font.helvetica();
  final fontOblique = pw.Font.helveticaOblique();

  const teal = PdfColor.fromInt(0xFF1A7A6E);
  const white = PdfColors.white;
  const subtleWhite = PdfColor.fromInt(0xFFB0D4CF);
  const black = PdfColors.black;
  const grey600 = PdfColor.fromInt(0xFF4B5563);
  const grey400 = PdfColor.fromInt(0xFF9CA3AF);
  const tealLine = PdfColor.fromInt(0xFF9ECEC9);

  final sideNameStyle = pw.TextStyle(font: fontBold, fontSize: 15, color: white);
  final sideRoleStyle = pw.TextStyle(font: fontNormal, fontSize: 10, color: subtleWhite);
  final sideSectionStyle = pw.TextStyle(font: fontBold, fontSize: 9, color: white, letterSpacing: 1.0);
  final sideBodyStyle = pw.TextStyle(font: fontNormal, fontSize: 9, color: subtleWhite, lineSpacing: 1.8);

  final mainSectionStyle = pw.TextStyle(font: fontBold, fontSize: 10, color: teal, letterSpacing: 0.6);
  final jobTitleStyle = pw.TextStyle(font: fontBold, fontSize: 10, color: black);
  final companyStyle = pw.TextStyle(font: fontOblique, fontSize: 9.5, color: grey600);
  final dateStyle = pw.TextStyle(font: fontNormal, fontSize: 9, color: grey400);
  final bodyStyle = pw.TextStyle(font: fontNormal, fontSize: 9.5, color: grey600, lineSpacing: 1.8);

  final info = resume.personalInfo;
  final contactItems = [info.email, info.phone, info.location, info.linkedin, info.github]
      .where((s) => s.isNotEmpty)
      .toList();

  // ─── Left sidebar children
  final sidebarChildren = <pw.Widget>[];
  if (info.name.isNotEmpty) sidebarChildren.add(pw.Text(info.name, style: sideNameStyle));
  if (info.role.isNotEmpty) {
    sidebarChildren.add(pw.SizedBox(height: 4));
    sidebarChildren.add(pw.Text(info.role, style: sideRoleStyle));
  }
  sidebarChildren.add(
    pw.Container(margin: const pw.EdgeInsets.symmetric(vertical: 12), height: 0.5, color: subtleWhite),
  );
  if (contactItems.isNotEmpty) {
    sidebarChildren.add(pw.Text('CONTACT', style: sideSectionStyle));
    sidebarChildren.add(pw.SizedBox(height: 8));
    for (final c in contactItems) {
      sidebarChildren.add(pw.Text(c, style: sideBodyStyle));
      sidebarChildren.add(pw.SizedBox(height: 4));
    }
  }
  if (resume.skills.isNotEmpty) {
    sidebarChildren.add(pw.SizedBox(height: 14));
    sidebarChildren.add(pw.Text('SKILLS', style: sideSectionStyle));
    sidebarChildren.add(
      pw.Container(margin: const pw.EdgeInsets.symmetric(vertical: 6), height: 0.5, color: subtleWhite),
    );
    for (final skill in resume.skills) {
      sidebarChildren.add(pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Container(width: 4, height: 4, decoration: const pw.BoxDecoration(color: white, shape: pw.BoxShape.circle)),
          pw.SizedBox(width: 6),
          pw.Expanded(child: pw.Text(skill, style: sideBodyStyle)),
        ],
      ));
      sidebarChildren.add(pw.SizedBox(height: 4));
    }
  }

  // ─── Right main-column children
  pw.Widget mainSection(String title) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 12, bottom: 4),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Container(width: 3, height: 11, color: teal),
                pw.SizedBox(width: 6),
                pw.Text(title.toUpperCase(), style: mainSectionStyle),
              ],
            ),
            pw.SizedBox(height: 3),
            pw.Container(height: 0.5, color: tealLine),
          ],
        ),
      );

  final mainChildren = <pw.Widget>[];
  if (resume.summary.isNotEmpty) {
    mainChildren.add(mainSection('Summary'));
    mainChildren.add(pw.Text(resume.summary, style: bodyStyle));
  }
  if (resume.experience.isNotEmpty) {
    mainChildren.add(mainSection('Experience'));
    for (final exp in resume.experience) {
      mainChildren.add(pw.SizedBox(height: 5));
      mainChildren.add(pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (exp.role.isNotEmpty) pw.Text(exp.role, style: jobTitleStyle),
                if (exp.company.isNotEmpty) pw.Text(exp.company, style: companyStyle),
              ],
            ),
          ),
          if (_dateRange(exp).isNotEmpty) pw.Text(_dateRange(exp), style: dateStyle),
        ],
      ));
      for (final b in exp.bullets) {
        if (b.trim().isNotEmpty) {
          mainChildren.add(pw.Padding(
            padding: const pw.EdgeInsets.only(left: 10, top: 2),
            child: pw.Text('• $b', style: bodyStyle),
          ));
        }
      }
    }
  }
  if (resume.education.isNotEmpty) {
    mainChildren.add(mainSection('Education'));
    for (final edu in resume.education) {
      final years = (edu.startYear.isNotEmpty || edu.endYear.isNotEmpty)
          ? '${edu.startYear}–${edu.endYear}'
          : '';
      final degreeField = [edu.degree, edu.field].where((s) => s.isNotEmpty).join(', ');
      mainChildren.add(pw.SizedBox(height: 5));
      mainChildren.add(pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (degreeField.isNotEmpty) pw.Text(degreeField, style: jobTitleStyle),
                if (edu.institution.isNotEmpty) pw.Text(edu.institution, style: companyStyle),
                if (edu.gpa.isNotEmpty) pw.Text('GPA: ${edu.gpa}', style: bodyStyle),
              ],
            ),
          ),
          if (years.isNotEmpty) pw.Text(years, style: dateStyle),
        ],
      ));
    }
  }
  if (resume.projects.isNotEmpty) {
    mainChildren.add(mainSection('Projects'));
    for (final proj in resume.projects) {
      mainChildren.add(pw.SizedBox(height: 5));
      mainChildren.add(pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(children: [
            if (proj.name.isNotEmpty) pw.Text(proj.name, style: jobTitleStyle),
            if (proj.techStack.isNotEmpty) ...[
              pw.Text('  |  ', style: bodyStyle),
              pw.Expanded(child: pw.Text('Tech: ${proj.techStack}', style: companyStyle)),
            ],
          ]),
          if (proj.description.isNotEmpty) pw.Text(proj.description, style: bodyStyle),
          if (proj.link.isNotEmpty) pw.Text(proj.link, style: companyStyle),
        ],
      ));
    }
  }
  if (resume.certifications.isNotEmpty) {
    mainChildren.add(mainSection('Certifications'));
    for (final cert in resume.certifications) {
      mainChildren.add(pw.SizedBox(height: 4));
      mainChildren.add(pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (cert.name.isNotEmpty) pw.Text(cert.name, style: jobTitleStyle),
                if (cert.issuer.isNotEmpty) pw.Text(cert.issuer, style: companyStyle),
              ],
            ),
          ),
          if (cert.date.isNotEmpty) pw.Text(cert.date, style: dateStyle),
        ],
      ));
    }
  }

  doc.addPage(pw.Page(
    pageFormat: PdfPageFormat.a4,
    margin: pw.EdgeInsets.zero,
    build: (_) => pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Container(
          width: 175,
          color: teal,
          padding: const pw.EdgeInsets.fromLTRB(16, 28, 14, 28),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: sidebarChildren,
          ),
        ),
        pw.Expanded(
          child: pw.Container(
            color: PdfColors.white,
            padding: const pw.EdgeInsets.fromLTRB(18, 24, 20, 20),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: mainChildren,
            ),
          ),
        ),
      ],
    ),
  ));
  return doc;
}

// ─────────────────────────────────────────────────────────────────
// TEMPLATE 6 — ELEGANT
// Times Roman serif, gold/amber accents, ornamental section headers
// ─────────────────────────────────────────────────────────────────
Future<pw.Document> _buildElegantTemplate(Resume resume) async {
  final doc = pw.Document();
  final fontBold = pw.Font.timesBold();
  final fontNormal = pw.Font.times();
  final fontOblique = pw.Font.timesItalic();

  const gold = PdfColor.fromInt(0xFF926B3A);
  const goldLight = PdfColor.fromInt(0xFFC09B6E);
  const black = PdfColors.black;
  const grey700 = PdfColor.fromInt(0xFF374151);
  const grey500 = PdfColor.fromInt(0xFF6B7280);

  final nameStyle = pw.TextStyle(font: fontBold, fontSize: 26, color: black);
  final roleStyle = pw.TextStyle(font: fontOblique, fontSize: 13, color: gold);
  final contactStyle = pw.TextStyle(font: fontNormal, fontSize: 10, color: grey700);
  final sectionStyle = pw.TextStyle(font: fontBold, fontSize: 10, color: gold, letterSpacing: 1.5);
  final jobTitleStyle = pw.TextStyle(font: fontBold, fontSize: 10.5, color: black);
  final companyStyle = pw.TextStyle(font: fontOblique, fontSize: 10, color: grey700);
  final dateStyle = pw.TextStyle(font: fontNormal, fontSize: 10, color: grey500);
  final bodyStyle = pw.TextStyle(font: fontNormal, fontSize: 10, color: grey700, lineSpacing: 2);

  pw.Widget section(String title) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 14, bottom: 4),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              children: [
                pw.Container(height: 0.5, width: 36, color: goldLight),
                pw.SizedBox(width: 10),
                pw.Text(title.toUpperCase(), style: sectionStyle),
                pw.SizedBox(width: 10),
                pw.Container(height: 0.5, width: 36, color: goldLight),
              ],
            ),
            pw.SizedBox(height: 5),
          ],
        ),
      );

  final info = resume.personalInfo;
  final contactTxt = _contactLine(info);

  final content = <pw.Widget>[
    pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        if (info.name.isNotEmpty) pw.Text(info.name, style: nameStyle),
        pw.Container(
          margin: const pw.EdgeInsets.symmetric(vertical: 5),
          height: 1.5,
          width: 80,
          color: gold,
        ),
        if (info.role.isNotEmpty) pw.Text(info.role, style: roleStyle),
        if (contactTxt.isNotEmpty) ...[
          pw.SizedBox(height: 5),
          pw.Text(contactTxt, style: contactStyle, textAlign: pw.TextAlign.center),
        ],
      ],
    ),
  ];

  _appendCommonSections(content, resume, section, jobTitleStyle, companyStyle, dateStyle, bodyStyle);

  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.symmetric(horizontal: 48, vertical: 36),
    build: (_) => content,
  ));
  return doc;
}

// ─────────────────────────────────────────────────────────────────
// TEMPLATE 7 — BOLD HERO
// Full-width coral header block with white name/role, bold sections
// ─────────────────────────────────────────────────────────────────
Future<pw.Document> _buildBoldHeroTemplate(Resume resume) async {
  final doc = pw.Document();
  final fontBold = pw.Font.helveticaBold();
  final fontNormal = pw.Font.helvetica();
  final fontOblique = pw.Font.helveticaOblique();

  const coral = PdfColor.fromInt(0xFFC0392B);
  const white = PdfColors.white;
  const coralSubtle = PdfColor.fromInt(0xFFEBA9A2);
  const black = PdfColors.black;
  const grey700 = PdfColor.fromInt(0xFF374151);
  const grey500 = PdfColor.fromInt(0xFF6B7280);

  final nameStyle = pw.TextStyle(font: fontBold, fontSize: 22, color: white);
  final roleStyle = pw.TextStyle(font: fontNormal, fontSize: 12, color: coralSubtle);
  final contactStyleBanner = pw.TextStyle(font: fontNormal, fontSize: 9.5, color: coralSubtle);
  final sectionStyle = pw.TextStyle(font: fontBold, fontSize: 11, color: coral, letterSpacing: 1.0);
  final jobTitleStyle = pw.TextStyle(font: fontBold, fontSize: 10.5, color: black);
  final companyStyle = pw.TextStyle(font: fontOblique, fontSize: 10, color: grey700);
  final dateStyle = pw.TextStyle(font: fontNormal, fontSize: 10, color: grey500);
  final bodyStyle = pw.TextStyle(font: fontNormal, fontSize: 10, color: grey700, lineSpacing: 2);

  pw.Widget section(String title) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(height: 14),
          pw.Text(title.toUpperCase(), style: sectionStyle),
          pw.Container(
            margin: const pw.EdgeInsets.only(top: 3),
            height: 2,
            color: coral,
          ),
        ],
      );

  final info = resume.personalInfo;
  final contactTxt = _contactLine(info);

  final content = <pw.Widget>[
    pw.Container(
      color: coral,
      padding: const pw.EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          if (info.name.isNotEmpty) pw.Text(info.name, style: nameStyle),
          if (info.role.isNotEmpty) ...[
            pw.SizedBox(height: 3),
            pw.Text(info.role, style: roleStyle),
          ],
          if (contactTxt.isNotEmpty) ...[
            pw.SizedBox(height: 6),
            pw.Text(contactTxt, style: contactStyleBanner),
          ],
        ],
      ),
    ),
  ];

  _appendCommonSections(content, resume, section, jobTitleStyle, companyStyle, dateStyle, bodyStyle);

  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.only(left: 0, right: 0, top: 0, bottom: 32),
    build: (_) => content,
    header: (_) => pw.SizedBox(height: 0),
  ));
  return doc;
}

// ─────────────────────────────────────────────────────────────────
// TEMPLATE 8 — CLEAN PRO
// Steel blue accents, minimalist whitespace-focused layout
// ─────────────────────────────────────────────────────────────────
Future<pw.Document> _buildCleanProTemplate(Resume resume) async {
  final doc = pw.Document();
  final fontBold = pw.Font.helveticaBold();
  final fontNormal = pw.Font.helvetica();
  final fontOblique = pw.Font.helveticaOblique();

  const steel = PdfColor.fromInt(0xFF3B6FA0);
  const steelLight = PdfColor.fromInt(0xFF6F9FC8);
  const black = PdfColors.black;
  const grey700 = PdfColor.fromInt(0xFF374151);
  const grey500 = PdfColor.fromInt(0xFF6B7280);

  final nameStyle = pw.TextStyle(font: fontBold, fontSize: 24, color: steel);
  final roleStyle = pw.TextStyle(font: fontNormal, fontSize: 12, color: grey700);
  final contactStyle = pw.TextStyle(font: fontNormal, fontSize: 10, color: grey500);
  final sectionStyle = pw.TextStyle(font: fontBold, fontSize: 10, color: steel, letterSpacing: 2.0);
  final jobTitleStyle = pw.TextStyle(font: fontBold, fontSize: 10.5, color: black);
  final companyStyle = pw.TextStyle(font: fontOblique, fontSize: 10, color: grey700);
  final dateStyle = pw.TextStyle(font: fontNormal, fontSize: 10, color: grey500);
  final bodyStyle = pw.TextStyle(font: fontNormal, fontSize: 10, color: grey700, lineSpacing: 2);

  pw.Widget section(String title) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(height: 16),
          pw.Text(title.toUpperCase(), style: sectionStyle),
          pw.SizedBox(height: 3),
          pw.Container(height: 1, color: steelLight),
          pw.SizedBox(height: 2),
        ],
      );

  final info = resume.personalInfo;
  final contactTxt = _contactLine(info);

  final content = <pw.Widget>[
    pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        if (info.name.isNotEmpty) pw.Text(info.name, style: nameStyle),
        if (info.role.isNotEmpty) ...[
          pw.SizedBox(height: 2),
          pw.Text(info.role, style: roleStyle),
        ],
        if (contactTxt.isNotEmpty) ...[
          pw.SizedBox(height: 5),
          pw.Text(contactTxt, style: contactStyle),
        ],
        pw.SizedBox(height: 8),
        pw.Container(height: 2, color: steel),
      ],
    ),
  ];

  _appendCommonSections(content, resume, section, jobTitleStyle, companyStyle, dateStyle, bodyStyle);

  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.symmetric(horizontal: 40, vertical: 36),
    build: (_) => content,
  ));
  return doc;
}

// ─────────────────────────────────────────────────────────────────
// Shared section content builder (used by all templates)
// ─────────────────────────────────────────────────────────────────
void _appendCommonSections(
  List<pw.Widget> content,
  Resume resume,
  pw.Widget Function(String) sectionFn,
  pw.TextStyle jobTitleStyle,
  pw.TextStyle companyStyle,
  pw.TextStyle dateStyle,
  pw.TextStyle bodyStyle,
) {
  // Summary
  if (resume.summary.isNotEmpty) {
    content.add(sectionFn('Professional Summary'));
    content.add(pw.Text(resume.summary, style: bodyStyle));
  }

  // Experience
  if (resume.experience.isNotEmpty) {
    content.add(sectionFn('Work Experience'));
    for (final exp in resume.experience) {
      final dr = _dateRange(exp);
      content.add(pw.SizedBox(height: 6));
      content.add(pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (exp.role.isNotEmpty) pw.Text(exp.role, style: jobTitleStyle),
                if (exp.company.isNotEmpty) pw.Text(exp.company, style: companyStyle),
              ],
            ),
          ),
          if (dr.isNotEmpty) pw.Text(dr, style: dateStyle),
        ],
      ));
      for (final bullet in exp.bullets) {
        if (bullet.trim().isNotEmpty) {
          content.add(pw.Padding(
            padding: const pw.EdgeInsets.only(left: 12, top: 2),
            child: pw.Text('•  $bullet', style: bodyStyle),
          ));
        }
      }
    }
  }

  // Education
  if (resume.education.isNotEmpty) {
    content.add(sectionFn('Education'));
    for (final edu in resume.education) {
      final years = (edu.startYear.isNotEmpty || edu.endYear.isNotEmpty)
          ? '${edu.startYear} – ${edu.endYear}'
          : '';
      final degreeField =
          [edu.degree, edu.field].where((s) => s.isNotEmpty).join(', ');
      content.add(pw.SizedBox(height: 6));
      content.add(pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (degreeField.isNotEmpty) pw.Text(degreeField, style: jobTitleStyle),
                if (edu.institution.isNotEmpty) pw.Text(edu.institution, style: companyStyle),
                if (edu.gpa.isNotEmpty) pw.Text('GPA / Score: ${edu.gpa}', style: bodyStyle),
              ],
            ),
          ),
          if (years.isNotEmpty) pw.Text(years, style: dateStyle),
        ],
      ));
    }
  }

  // Skills
  if (resume.skills.isNotEmpty) {
    content.add(sectionFn('Skills'));
    content.add(pw.Text(resume.skills.join('  •  '), style: bodyStyle));
  }

  // Projects
  if (resume.projects.isNotEmpty) {
    content.add(sectionFn('Projects'));
    for (final proj in resume.projects) {
      content.add(pw.SizedBox(height: 6));
      content.add(pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(children: [
            if (proj.name.isNotEmpty) pw.Text(proj.name, style: jobTitleStyle),
            if (proj.techStack.isNotEmpty) ...[
              pw.Text('  |  ', style: bodyStyle),
              pw.Expanded(child: pw.Text('Tech: ${proj.techStack}', style: companyStyle)),
            ],
          ]),
          if (proj.description.isNotEmpty) pw.Text(proj.description, style: bodyStyle),
          if (proj.link.isNotEmpty) pw.Text(proj.link, style: companyStyle),
        ],
      ));
    }
  }

  // Certifications
  if (resume.certifications.isNotEmpty) {
    content.add(sectionFn('Certifications'));
    for (final cert in resume.certifications) {
      content.add(pw.SizedBox(height: 4));
      content.add(pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (cert.name.isNotEmpty) pw.Text(cert.name, style: jobTitleStyle),
                if (cert.issuer.isNotEmpty) pw.Text(cert.issuer, style: companyStyle),
              ],
            ),
          ),
          if (cert.date.isNotEmpty) pw.Text(cert.date, style: dateStyle),
        ],
      ));
    }
  }
}

// Needed for type resolution — Uint8List is from dart:typed_data
// imported transitively via pdf package already, but we reference it
// in the build method return type via PdfPreview.
// ignore_for_file: unnecessary_import
