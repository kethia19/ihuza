import 'package:flutter/material.dart';

/// Static reference data used to populate pickers and browse UI.
/// Centralised so the same canonical lists drive posting, filtering and search.

/// A browse category with its icon (matches the mockup's "Browse by category").
class OppCategory {
  final String label;
  final IconData icon;
  const OppCategory(this.label, this.icon);
}

const List<OppCategory> kCategories = [
  OppCategory('Design', Icons.brush_outlined),
  OppCategory('Engineering', Icons.code_rounded),
  OppCategory('Marketing', Icons.campaign_outlined),
  OppCategory('Data', Icons.insights_outlined),
  OppCategory('Other', Icons.category_outlined),
];

/// Commitment options shown when posting an opportunity.
const List<String> kCommitments = [
  'Part-time (4–6 hrs/week)',
  'Part-time (8–10 hrs/week)',
  'Full-time (internship)',
  'Project-based',
  'Flexible',
];

/// Location / work-mode options.
const List<String> kLocations = [
  'On-campus',
  'Remote',
  'Kigali',
  'Hybrid',
];

/// Sectors a startup can belong to (aligned with ALU Ventures Lab sectors).
const List<String> kSectors = [
  'HealthTech',
  'EdTech',
  'FinTech',
  'AgriTech',
  'Circular Economy',
  'Creative / Media',
  'E-commerce',
  'Social Impact',
  'Other',
];

/// Suggested skills students can tap to add to their profile, and startups can
/// require on a role.
const List<String> kSkillSuggestions = [
  'Flutter',
  'Dart',
  'UX Design',
  'UI Design',
  'Research',
  'Marketing',
  'Content Writing',
  'Social Media',
  'Data Analysis',
  'Firebase',
  'Problem Solving',
  'Community',
  'Operations',
  'Business Analysis',
  'Video Editing',
  'Graphic Design',
];
