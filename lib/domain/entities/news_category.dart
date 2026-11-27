/// Editorial sections used across all sources. Each publisher tags stories
/// differently (labels, URL slugs); the [CategoryClassifier] maps them onto
/// this shared vocabulary.
enum NewsCategory {
  national('Bangladesh'),
  politics('Politics'),
  international('World'),
  economy('Business'),
  sports('Sports'),
  entertainment('Entertainment'),
  technology('Technology'),
  lifestyle('Lifestyle'),
  health('Health'),
  education('Education'),
  opinion('Opinion'),
  others('Others');

  const NewsCategory(this.label);

  /// Display name shown in the UI.
  final String label;

  static NewsCategory fromName(String? name) => NewsCategory.values
      .firstWhere((c) => c.name == name, orElse: () => NewsCategory.others);
}
