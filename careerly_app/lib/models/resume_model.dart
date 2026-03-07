class PersonalInfo {
  String name;
  String role;
  String email;
  String phone;
  String location;
  String linkedin;
  String github;

  PersonalInfo({
    this.name = '',
    this.role = '',
    this.email = '',
    this.phone = '',
    this.location = '',
    this.linkedin = '',
    this.github = '',
  });

  factory PersonalInfo.fromJson(Map<String, dynamic> json) => PersonalInfo(
        name: json['name'] ?? '',
        role: json['role'] ?? '',
        email: json['email'] ?? '',
        phone: json['phone'] ?? '',
        location: json['location'] ?? '',
        linkedin: json['linkedin'] ?? '',
        github: json['github'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'role': role,
        'email': email,
        'phone': phone,
        'location': location,
        'linkedin': linkedin,
        'github': github,
      };

  PersonalInfo copyWith({
    String? name, String? role, String? email,
    String? phone, String? location, String? linkedin, String? github,
  }) => PersonalInfo(
    name: name ?? this.name,
    role: role ?? this.role,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    location: location ?? this.location,
    linkedin: linkedin ?? this.linkedin,
    github: github ?? this.github,
  );
}

class Experience {
  String id;
  String company;
  String role;
  String startDate;
  String endDate;
  bool current;
  List<String> bullets;

  Experience({
    this.id = '',
    this.company = '',
    this.role = '',
    this.startDate = '',
    this.endDate = '',
    this.current = false,
    List<String>? bullets,
  }) : bullets = bullets ?? [];

  factory Experience.fromJson(Map<String, dynamic> json) => Experience(
        id: json['_id'] ?? '',
        company: json['company'] ?? '',
        role: json['role'] ?? '',
        startDate: json['startDate'] ?? '',
        endDate: json['endDate'] ?? '',
        current: json['current'] ?? false,
        bullets: List<String>.from(json['bullets'] ?? []),
      );

  Map<String, dynamic> toJson() => {
        'company': company,
        'role': role,
        'startDate': startDate,
        'endDate': endDate,
        'current': current,
        'bullets': bullets,
      };
}

class Education {
  String id;
  String institution;
  String degree;
  String field;
  String startYear;
  String endYear;
  String gpa;

  Education({
    this.id = '',
    this.institution = '',
    this.degree = '',
    this.field = '',
    this.startYear = '',
    this.endYear = '',
    this.gpa = '',
  });

  factory Education.fromJson(Map<String, dynamic> json) => Education(
        id: json['_id'] ?? '',
        institution: json['institution'] ?? '',
        degree: json['degree'] ?? '',
        field: json['field'] ?? '',
        startYear: json['startYear'] ?? '',
        endYear: json['endYear'] ?? '',
        gpa: json['gpa'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'institution': institution,
        'degree': degree,
        'field': field,
        'startYear': startYear,
        'endYear': endYear,
        'gpa': gpa,
      };
}

class Project {
  String id;
  String name;
  String description;
  String techStack;
  String link;

  Project({
    this.id = '',
    this.name = '',
    this.description = '',
    this.techStack = '',
    this.link = '',
  });

  factory Project.fromJson(Map<String, dynamic> json) => Project(
        id: json['_id'] ?? '',
        name: json['name'] ?? '',
        description: json['description'] ?? '',
        techStack: json['techStack'] ?? '',
        link: json['link'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'techStack': techStack,
        'link': link,
      };
}

class Certification {
  String id;
  String name;
  String issuer;
  String date;

  Certification({
    this.id = '',
    this.name = '',
    this.issuer = '',
    this.date = '',
  });

  factory Certification.fromJson(Map<String, dynamic> json) => Certification(
        id: json['_id'] ?? '',
        name: json['name'] ?? '',
        issuer: json['issuer'] ?? '',
        date: json['date'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'issuer': issuer,
        'date': date,
      };
}

class Resume {
  String id;
  String title;
  PersonalInfo personalInfo;
  String summary;
  List<Experience> experience;
  List<Education> education;
  List<String> skills;
  List<Project> projects;
  List<Certification> certifications;
  DateTime? createdAt;
  DateTime? updatedAt;

  Resume({
    this.id = '',
    this.title = 'My Resume',
    PersonalInfo? personalInfo,
    this.summary = '',
    List<Experience>? experience,
    List<Education>? education,
    List<String>? skills,
    List<Project>? projects,
    List<Certification>? certifications,
    this.createdAt,
    this.updatedAt,
  })  : personalInfo = personalInfo ?? PersonalInfo(),
        experience = experience ?? [],
        education = education ?? [],
        skills = skills ?? [],
        projects = projects ?? [],
        certifications = certifications ?? [];

  factory Resume.fromJson(Map<String, dynamic> json) => Resume(
        id: json['_id'] ?? '',
        title: json['title'] ?? 'My Resume',
        personalInfo: json['personalInfo'] != null
            ? PersonalInfo.fromJson(json['personalInfo'])
            : PersonalInfo(),
        summary: json['summary'] ?? '',
        experience: (json['experience'] as List<dynamic>? ?? [])
            .map((e) => Experience.fromJson(e))
            .toList(),
        education: (json['education'] as List<dynamic>? ?? [])
            .map((e) => Education.fromJson(e))
            .toList(),
        skills: List<String>.from(json['skills'] ?? []),
        projects: (json['projects'] as List<dynamic>? ?? [])
            .map((e) => Project.fromJson(e))
            .toList(),
        certifications: (json['certifications'] as List<dynamic>? ?? [])
            .map((e) => Certification.fromJson(e))
            .toList(),
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'])
            : null,
        updatedAt: json['updatedAt'] != null
            ? DateTime.tryParse(json['updatedAt'])
            : null,
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'personalInfo': personalInfo.toJson(),
        'summary': summary,
        'experience': experience.map((e) => e.toJson()).toList(),
        'education': education.map((e) => e.toJson()).toList(),
        'skills': skills,
        'projects': projects.map((e) => e.toJson()).toList(),
        'certifications': certifications.map((e) => e.toJson()).toList(),
      };
}
