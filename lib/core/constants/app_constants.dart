/// Project-wide constants.
abstract final class AppConstants {
  /// Permanent artifact ID: `ART-` followed by four digits (e.g. `ART-0001`).
  /// Independent of the museum number; never edited or reused.
  static final RegExp artifactIdPattern = RegExp(r'^ART-\d{4}$');

  static bool isValidArtifactId(String value) => artifactIdPattern.hasMatch(value);
}
