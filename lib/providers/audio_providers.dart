import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/audio_storage_service.dart';

/// Where the admin dashboard's audio recordings go. Currently always
/// [NotConfiguredAudioStorageService] — the only line to change once the
/// user approves a real storage provider (Supabase Storage is under
/// evaluation; nothing is wired up yet, by design).
final audioStorageServiceProvider = Provider<AudioStorageService>((ref) => const NotConfiguredAudioStorageService());
