import '../models/artifact.dart';
import '../models/museum_collection.dart';
import 'generated/app_localizations.dart';

/// Localised labels for collection data: field labels (the Arabic ones are
/// exactly the PDF's), proposed categories and derived periods.
extension CollectionLabels on AppLocalizations {
  String fieldLabel(ArtifactField field) => switch (field) {
        ArtifactField.name => fieldName,
        ArtifactField.currentCity => fieldCurrentCity,
        ArtifactField.museum => fieldMuseum,
        ArtifactField.date => fieldDate,
        ArtifactField.museumNumber => fieldMuseumNumber,
        ArtifactField.materialsTechniques => fieldMaterialsTechniques,
        ArtifactField.dimensions => fieldDimensions,
        ArtifactField.periodDynasty => fieldPeriodDynasty,
        ArtifactField.provenance => fieldProvenance,
        ArtifactField.description => fieldDescription,
      };

  /// The category's name in the interface language. In Arabic this is the
  /// proposed name from the data; in English, the app's label for its key
  /// (falling back to the Arabic name for categories added later).
  String categoryName(MuseumCategory category) {
    if (localeName.startsWith('ar')) return category.nameAr;
    return switch (category.key) {
          'royal_sculpture' => categoryRoyalSculpture,
          'deities' => categoryDeities,
          'private_individuals' => categoryPrivateIndividuals,
          'funerary' => categoryFunerary,
          'stelae' => categoryStelae,
          _ => null,
        } ??
        category.nameAr;
  }

  /// Label of a derived period key, or null for unknown keys.
  String? periodLabel(String? key) => switch (key) {
        'old_kingdom' => periodOldKingdom,
        'new_kingdom' => periodNewKingdom,
        'late_period' => periodLatePeriod,
        'ptolemaic' => periodPtolemaic,
        'roman' => periodRoman,
        _ => null,
      };

  /// Derived period keys in chronological order (for filters).
  static const List<String> periodKeys = ['old_kingdom', 'new_kingdom', 'late_period', 'ptolemaic', 'roman'];
}
