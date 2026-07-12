import 'package:cloud_firestore/cloud_firestore.dart';

import 'enums.dart';

/// An internship / role posted by a startup. Mirrors `opportunities/{id}`.
///
/// We denormalise [startupName] and [startupVerified] onto each opportunity so
/// discovery lists render without a second read per card. This is a deliberate
/// NoSQL trade-off: cheaper, faster reads in exchange for updating a few copies
/// if a startup renames — a scalability point worth explaining in the demo.
class Opportunity {
  final String id;
  final String startupId;
  final String startupName;
  final bool startupVerified;
  final String title;
  final String description;

  /// One of the browse categories: Design, Engineering, Marketing, Data, Other.
  final String category;
  final List<String> skillsRequired;
  final String commitment; // "Part-time (8–10 hrs/week)"
  final String location; // "On-campus", "Remote", "Kigali"
  final OpportunityStatus status;
  final DateTime postedAt;

  const Opportunity({
    required this.id,
    required this.startupId,
    required this.startupName,
    this.startupVerified = false,
    required this.title,
    required this.description,
    required this.category,
    this.skillsRequired = const [],
    required this.commitment,
    required this.location,
    this.status = OpportunityStatus.open,
    required this.postedAt,
  });

  bool get isOpen => status == OpportunityStatus.open;

  factory Opportunity.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Opportunity(
      id: doc.id,
      startupId: data['startupId'] as String? ?? '',
      startupName: data['startupName'] as String? ?? '',
      startupVerified: data['startupVerified'] as bool? ?? false,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      category: data['category'] as String? ?? 'Other',
      skillsRequired:
          List<String>.from(data['skillsRequired'] as List? ?? const []),
      commitment: data['commitment'] as String? ?? '',
      location: data['location'] as String? ?? '',
      status: OpportunityStatus.fromString(data['status'] as String?),
      postedAt: (data['postedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'startupId': startupId,
        'startupName': startupName,
        'startupVerified': startupVerified,
        'title': title,
        'description': description,
        'category': category,
        'skillsRequired': skillsRequired,
        'commitment': commitment,
        'location': location,
        'status': status.asString,
        'postedAt': Timestamp.fromDate(postedAt),
        // Lowercased keywords for cheap prefix search (see repository).
        'searchTerms': _searchTerms(title, skillsRequired, category),
      };

  static List<String> _searchTerms(
      String title, List<String> skills, String category) {
    final set = <String>{};
    for (final word in title.toLowerCase().split(RegExp(r'\s+'))) {
      if (word.isNotEmpty) set.add(word);
    }
    for (final s in skills) {
      set.add(s.toLowerCase());
    }
    set.add(category.toLowerCase());
    return set.toList();
  }

  Opportunity copyWith({
    String? title,
    String? description,
    String? category,
    List<String>? skillsRequired,
    String? commitment,
    String? location,
    OpportunityStatus? status,
  }) {
    return Opportunity(
      id: id,
      startupId: startupId,
      startupName: startupName,
      startupVerified: startupVerified,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      skillsRequired: skillsRequired ?? this.skillsRequired,
      commitment: commitment ?? this.commitment,
      location: location ?? this.location,
      status: status ?? this.status,
      postedAt: postedAt,
    );
  }
}
