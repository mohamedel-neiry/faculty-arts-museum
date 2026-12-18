import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../core/network/api_failure.dart';
import '../models/met_artwork.dart';
import '../models/met_search_result.dart';
import '../services/met_museum_api_service.dart';

/// One loaded page of the Explore list.
@immutable
class MetArtworkPage {
  const MetArtworkPage({required this.artworks, required this.total, required this.nextOffset});

  final List<MetArtwork> artworks;

  /// How many objects match the search in total.
  final int total;

  /// Offset of the next page; equal to [total] or more when none is left.
  final int nextOffset;

  bool get hasMore => nextOffset < total;
}

/// Loads Egyptian Art objects from The Met a page at a time.
///
/// The search endpoint returns only IDs, so each page then asks for its
/// objects in parallel. An ID the API no longer resolves (404) is skipped
/// instead of failing the page. Each object is requested at most once per
/// session: a request in flight is shared, and a loaded object is kept, so
/// reopening it or meeting it again in another search costs nothing. Only the
/// search request can be cancelled; object requests always finish, which is
/// what makes sharing them safe (a superseded search simply ignores them).
class MetCollectionRepository {
  MetCollectionRepository(this._api);

  static const int pageSize = 12;

  final MetMuseumApiService _api;
  final Map<int, Future<MetArtwork>> _artworks = {};

  Future<MetArtworkPage> loadPage({required String query, required int offset, CancelToken? cancelToken}) async {
    final MetSearchResult result = await _api.searchEgyptianArt(
      query: query,
      offset: offset,
      limit: pageSize,
      cancelToken: cancelToken,
    );
    final List<MetArtwork?> artworks = await Future.wait([
      for (final int id in result.objectIds) _artworkOrNull(id),
    ]);
    return MetArtworkPage(
      artworks: [for (final MetArtwork? artwork in artworks) ?artwork],
      total: result.total,
      nextOffset: result.objectIds.isEmpty ? result.total : offset + result.objectIds.length,
    );
  }

  /// The object with [id]: from memory when already loaded or loading, else
  /// from the API. A failed request is forgotten so it can be tried again.
  Future<MetArtwork> artwork(int id) => _artworks[id] ??= _fetch(id);

  Future<MetArtwork> _fetch(int id) async {
    try {
      return await _api.fetchObject(id);
    } on ApiFailure {
      _artworks.removeWhere((key, _) => key == id);
      rethrow;
    }
  }

  Future<MetArtwork?> _artworkOrNull(int id) async {
    try {
      return await artwork(id);
    } on ApiFailure catch (failure) {
      if (failure.isNotFound) return null;
      rethrow;
    }
  }
}
