/// Enum yang dipakai bersama. `value` = string yang disimpan di database.
library;

enum CampaignStatus {
  draft('draft', 'Draft'),
  planning('planning', 'Planning'),
  active('active', 'Active'),
  completed('completed', 'Completed'),
  archived('archived', 'Archived');

  const CampaignStatus(this.value, this.label);
  final String value;
  final String label;

  static CampaignStatus fromValue(String? v) =>
      values.firstWhere((e) => e.value == v, orElse: () => draft);
}

enum ContentStatus {
  idea('idea', 'Idea'),
  briefed('briefed', 'Briefed'),
  inProduction('in_production', 'In Production'),
  review('review', 'Review'),
  ready('ready', 'Ready'),
  published('published', 'Published');

  const ContentStatus(this.value, this.label);
  final String value;
  final String label;

  static ContentStatus fromValue(String? v) =>
      values.firstWhere((e) => e.value == v, orElse: () => idea);
}

enum ContentType {
  staticPost('static_post', 'Static Post'),
  carousel('carousel', 'Carousel'),
  reel('reel', 'Reel'),
  story('story', 'Story'),
  video('video', 'Video'),
  other('other', 'Other');

  const ContentType(this.value, this.label);
  final String value;
  final String label;

  static ContentType fromValue(String? v) =>
      values.firstWhere((e) => e.value == v, orElse: () => other);
}

enum FunnelStage {
  awareness('awareness', 'Awareness'),
  consideration('consideration', 'Consideration'),
  conversion('conversion', 'Conversion'),
  retention('retention', 'Retention');

  const FunnelStage(this.value, this.label);
  final String value;
  final String label;

  static FunnelStage fromValue(String? v) =>
      values.firstWhere((e) => e.value == v, orElse: () => awareness);
}