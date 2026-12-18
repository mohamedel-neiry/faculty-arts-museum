import 'package:flutter/foundation.dart';

/// One object of The Metropolitan Museum of Art, as returned by
/// `GET /public/collection/v1/objects/{objectID}`.
///
/// External content: it is shown only on the "Explore more" pages, clearly
/// labelled, and never mixed with the faculty museum's own catalogue.
/// Every text field may be missing or empty in the API's answer; they are
/// read as empty strings so the interface can leave them out.
@immutable
class MetArtwork {
  const MetArtwork({
    required this.id,
    this.title = '',
    this.objectName = '',
    this.date = '',
    this.period = '',
    this.dynasty = '',
    this.medium = '',
    this.dimensions = '',
    this.department = '',
    this.creditLine = '',
    this.accessionNumber = '',
    this.findspot = '',
    this.imageUrl = '',
    this.thumbnailUrl = '',
    this.additionalImageUrls = const [],
    this.objectUrl = '',
    this.isPublicDomain = false,
  });

  /// Parses one object. Throws [FormatException] when `objectID` is missing,
  /// since an object without its ID cannot be opened or linked.
  factory MetArtwork.fromJson(Map<String, dynamic> json) {
    final Object? id = json['objectID'];
    if (id is! num) throw const FormatException('Met object without an objectID');
    final String image = _text(json['primaryImage']);
    final String small = _text(json['primaryImageSmall']);
    return MetArtwork(
      id: id.toInt(),
      title: _text(json['title']),
      objectName: _text(json['objectName']),
      date: _text(json['objectDate']),
      period: _text(json['period']),
      dynasty: _text(json['dynasty']),
      medium: _text(json['medium']),
      dimensions: _text(json['dimensions']),
      department: _text(json['department']),
      creditLine: _text(json['creditLine']),
      accessionNumber: _text(json['accessionNumber']),
      findspot: [
        for (final String key in const ['locale', 'subregion', 'region', 'country'])
          if (_text(json[key]).isNotEmpty) _text(json[key]),
      ].join(', '),
      imageUrl: image.isNotEmpty ? image : small,
      thumbnailUrl: small.isNotEmpty ? small : image,
      additionalImageUrls: [
        if (json['additionalImages'] case final List<Object?> images)
          for (final Object? url in images)
            if (url is String && url.trim().isNotEmpty) url.trim(),
      ],
      objectUrl: _text(json['objectURL']),
      isPublicDomain: json['isPublicDomain'] == true,
    );
  }

  final int id;
  final String title;

  /// The object type, e.g. "Statue, Kaipunesut".
  final String objectName;
  final String date;
  final String period;
  final String dynasty;
  final String medium;
  final String dimensions;
  final String department;
  final String creditLine;
  final String accessionNumber;

  /// Where the object was found, from the most to the least specific place.
  final String findspot;

  /// The full-size photograph; empty when the Met publishes none.
  final String imageUrl;

  /// A web-sized photograph for lists; empty when the Met publishes none.
  final String thumbnailUrl;
  final List<String> additionalImageUrls;

  /// The object's page on metmuseum.org.
  final String objectUrl;
  final bool isPublicDomain;

  /// The title, or the object type when the title is empty.
  String get displayTitle => title.isNotEmpty ? title : objectName;

  /// Every photograph: the main one first, then the additional ones.
  List<String> get allImageUrls => [if (imageUrl.isNotEmpty) imageUrl, ...additionalImageUrls];

  static String _text(Object? value) => value is String ? value.trim() : '';

  @override
  bool operator ==(Object other) => other is MetArtwork && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
