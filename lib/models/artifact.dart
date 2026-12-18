import 'package:flutter/foundation.dart';

/// The ten fields of the PDF template, in the PDF's order
/// (MASTER_PROJECT_SPECIFICATION.md §6). [key] is the JSON key in the seed.
enum ArtifactField {
  name('name'),
  currentCity('current_city'),
  museum('museum'),
  date('date'),
  museumNumber('museum_number'),
  materialsTechniques('materials_techniques'),
  dimensions('dimensions'),
  periodDynasty('period_dynasty'),
  provenance('provenance'),
  description('description');

  const ArtifactField(this.key);

  final String key;

  /// The fields shown in the details table (everything except the name,
  /// which is the page heading, and the description, which has its own block).
  static const List<ArtifactField> detailFields = [
    museum,
    currentCity,
    date,
    museumNumber,
    periodDynasty,
    materialsTechniques,
    dimensions,
    provenance,
  ];
}

/// Text of one language layer: a value per [ArtifactField]. A missing or
/// empty value means "not provided"; nothing is ever filled in.
@immutable
class ArtifactText {
  const ArtifactText(this._values);

  factory ArtifactText.fromJson(Map<String, dynamic> json) {
    final Map<ArtifactField, String> values = {};
    for (final ArtifactField field in ArtifactField.values) {
      final Object? value = json[field.key];
      if (value is String && value.trim().isNotEmpty) values[field] = value;
    }
    return ArtifactText(values);
  }

  final Map<ArtifactField, String> _values;

  /// The value exactly as stored, or null when not provided.
  String? operator [](ArtifactField field) => _values[field];

  bool has(ArtifactField field) => _values.containsKey(field);

  bool get isEmpty => _values.isEmpty;

  Map<String, dynamic> toJson() => {
        for (final ArtifactField field in ArtifactField.values) field.key: _values[field],
      };
}

/// Mechanically parsed values used only for sorting and filtering
/// (never displayed in place of the source text).
@immutable
class ArtifactDerived {
  const ArtifactDerived({
    this.periodKey,
    this.dynasties = const [],
    this.dateRangeMin,
    this.dateRangeMax,
    this.era,
    this.heightCm,
  });

  factory ArtifactDerived.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> date = (json['date'] as Map?)?.cast<String, dynamic>() ?? const {};
    final Map<String, dynamic> dimensions = (json['dimensions'] as Map?)?.cast<String, dynamic>() ?? const {};
    return ArtifactDerived(
      periodKey: json['period_key_as_written'] as String?,
      dynasties: [for (final Object? d in (json['dynasties'] as List?) ?? const []) (d as num).toInt()],
      dateRangeMin: (date['range_min'] as num?)?.toInt(),
      dateRangeMax: (date['range_max'] as num?)?.toInt(),
      era: date['era'] as String?,
      heightCm: (dimensions['height_cm'] as num?)?.toDouble(),
    );
  }

  /// `old_kingdom`, `new_kingdom`, `late_period`, `ptolemaic`, `roman` or null.
  final String? periodKey;
  final List<int> dynasties;
  final int? dateRangeMin;
  final int? dateRangeMax;

  /// `BCE`, `CE` or null when the source states no era.
  final String? era;
  final double? heightCm;

  /// A sortable year (negative = BCE) from the start of the stated range,
  /// or null when the source gives no usable date or era.
  int? get sortYear {
    final int? year = dateRangeMax ?? dateRangeMin;
    if (year == null || era == null) return null;
    return era == 'BCE' ? -year : year;
  }

  Map<String, dynamic> toJson() => {
        'period_key_as_written': periodKey,
        'dynasties': dynasties,
        'date': {'range_min': dateRangeMin, 'range_max': dateRangeMax, 'era': era},
        'dimensions': {'height_cm': heightCm},
      };
}

/// Media attached to an artifact. All of it arrives gradually
/// (spec §7, §9); in the bundled seed every list is empty and every
/// reference null, so the UI shows clearly marked placeholders.
@immutable
class ArtifactMedia {
  const ArtifactMedia({
    this.images = const [],
    this.audioAr,
    this.audioEn,
    this.model3d,
  });

  factory ArtifactMedia.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ArtifactMedia();
    return ArtifactMedia(
      images: [for (final Object? i in (json['images'] as List?) ?? const []) i as String],
      audioAr: json['audio_ar'] as String?,
      audioEn: json['audio_en'] as String?,
      model3d: json['model_3d'] as String?,
    );
  }

  /// Image URLs or asset paths, the first being the primary photograph.
  final List<String> images;

  /// Arabic and English audio guides (MP3 URL or asset path), independent.
  final String? audioAr;
  final String? audioEn;

  /// A real 3D scan of this artifact (GLB/glTF URL or asset path).
  final String? model3d;

  bool get hasImages => images.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'images': images,
        'audio_ar': audioAr,
        'audio_en': audioEn,
        'model_3d': model3d,
      };
}

/// One museum object.
///
/// [source] is the verbatim Arabic from the PDF and is never modified.
/// [english] holds approved English text entered by people; it is empty for
/// all 21 seed artifacts (no machine translation, spec R5).
@immutable
class Artifact {
  const Artifact({
    required this.id,
    required this.workingId,
    required this.sequence,
    required this.pdfPage,
    required this.source,
    this.english = const ArtifactText({}),
    this.derived = const ArtifactDerived(),
    this.media = const ArtifactMedia(),
    this.museumId,
    this.cityId,
    this.categoryId,
    this.objectType,
    this.issueCount = 0,
  });

  /// Builds an artifact from a seed record (`data/artifacts.draft.json`).
  factory Artifact.fromSeedJson(Map<String, dynamic> json) {
    final Map<String, dynamic> sourceRef = (json['source'] as Map).cast<String, dynamic>();
    final int sequence = (sourceRef['sequence'] as num).toInt();
    final Map<String, dynamic> refs = (json['refs'] as Map?)?.cast<String, dynamic>() ?? const {};
    final Map<String, dynamic> proposed = (json['proposed'] as Map?)?.cast<String, dynamic>() ?? const {};
    return Artifact(
      id: permanentIdFor(sequence),
      workingId: json['id'] as String,
      sequence: sequence,
      pdfPage: (sourceRef['pdf_page'] as num).toInt(),
      source: ArtifactText.fromJson((json['ar'] as Map).cast<String, dynamic>()),
      english: json['en'] is Map ? ArtifactText.fromJson((json['en'] as Map).cast<String, dynamic>()) : const ArtifactText({}),
      derived: ArtifactDerived.fromJson((json['derived'] as Map?)?.cast<String, dynamic>() ?? const {}),
      media: ArtifactMedia.fromJson((json['media'] as Map?)?.cast<String, dynamic>()),
      museumId: refs['museum_id'] as String?,
      cityId: refs['city_id'] as String?,
      categoryId: proposed['category_id'] as String?,
      objectType: proposed['object_type'] as String?,
      issueCount: ((json['issues'] as List?) ?? const []).length,
    );
  }

  /// Reads the format written by [toJson] (the app's own storage format,
  /// later the Firestore document shape).
  factory Artifact.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> map(String key) => (json[key] as Map?)?.cast<String, dynamic>() ?? const {};
    final Map<String, dynamic> derived = map('derived');
    final Map<String, dynamic> date = (derived['date'] as Map?)?.cast<String, dynamic>() ?? const {};
    final Map<String, dynamic> dimensions = (derived['dimensions'] as Map?)?.cast<String, dynamic>() ?? const {};
    return Artifact(
      id: json['id'] as String,
      workingId: json['working_id'] as String,
      sequence: (json['sequence'] as num).toInt(),
      pdfPage: (json['pdf_page'] as num).toInt(),
      source: ArtifactText.fromJson(map('source')),
      english: ArtifactText.fromJson(map('en')),
      derived: ArtifactDerived(
        periodKey: derived['period_key_as_written'] as String?,
        dynasties: [for (final Object? d in (derived['dynasties'] as List?) ?? const []) (d as num).toInt()],
        dateRangeMin: (date['range_min'] as num?)?.toInt(),
        dateRangeMax: (date['range_max'] as num?)?.toInt(),
        era: date['era'] as String?,
        heightCm: (dimensions['height_cm'] as num?)?.toDouble(),
      ),
      media: ArtifactMedia.fromJson(map('media')),
      museumId: json['museum_id'] as String?,
      cityId: json['city_id'] as String?,
      categoryId: json['category_id'] as String?,
      objectType: json['object_type'] as String?,
      issueCount: (json['issue_count'] as num?)?.toInt() ?? 0,
    );
  }

  /// `ART-` and four digits from the PDF order (spec §5).
  static String permanentIdFor(int sequence) => 'ART-${sequence.toString().padLeft(4, '0')}';

  final String id;

  /// The analysis working ID (`a01`), kept for traceability only.
  final String workingId;
  final int sequence;
  final int pdfPage;
  final ArtifactText source;
  final ArtifactText english;
  final ArtifactDerived derived;
  final ArtifactMedia media;
  final String? museumId;
  final String? cityId;

  /// The proposed (not yet approved) category.
  final String? categoryId;

  /// The analyst's object type (`statue`, `head`, `stela`...), used for the
  /// placeholder icon only.
  final String? objectType;

  /// Number of flagged content issues recorded for this artifact.
  final int issueCount;

  /// The Arabic name as written (every seed artifact has one).
  String get nameAr => source[ArtifactField.name] ?? id;

  /// Whether approved English text exists for [field].
  bool hasEnglish(ArtifactField field) => english.has(field);

  @override
  bool operator ==(Object other) => other is Artifact && other.id == id;

  @override
  int get hashCode => id.hashCode;

  Map<String, dynamic> toJson() => {
        'id': id,
        'working_id': workingId,
        'sequence': sequence,
        'pdf_page': pdfPage,
        'source': source.toJson(),
        'en': english.toJson(),
        'derived': derived.toJson(),
        'media': media.toJson(),
        'museum_id': museumId,
        'city_id': cityId,
        'category_id': categoryId,
        'object_type': objectType,
        'issue_count': issueCount,
      };
}
