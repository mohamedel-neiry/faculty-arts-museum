import 'package:flutter/foundation.dart';

/// One page of `GET /public/collection/v1.1/search`: the total number of
/// matching objects and the IDs of this page's objects.
@immutable
class MetSearchResult {
  const MetSearchResult({required this.total, required this.objectIds});

  /// The API answers `"objectIDs": null` when nothing matches or when the
  /// offset is past the last result; both read as an empty page.
  factory MetSearchResult.fromJson(Map<String, dynamic> json) {
    final Object? total = json['total'];
    return MetSearchResult(
      total: total is num ? total.toInt() : 0,
      objectIds: [
        if (json['objectIDs'] case final List<Object?> ids)
          for (final Object? id in ids)
            if (id is num) id.toInt(),
      ],
    );
  }

  final int total;
  final List<int> objectIds;
}
