/// Severity used to style insight cards and to order the insights feed.
///
/// Kept in one shared location so the design-system widget
/// (`common/widgets/insight_card.dart`) and the feature model
/// (`features/insights/models/insight_models.dart`) cannot drift apart.
enum InsightPriority { low, normal, high }
