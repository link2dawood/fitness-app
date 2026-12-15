import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_service.dart';

enum CloudSyncStatus { synced, syncing, pending, offline, signInRequired }

class CloudSync {
  static const _key = 'fitness_cloud_outbox_v1';
  static final pending = ValueNotifier<bool>(false);
  static final status = ValueNotifier<CloudSyncStatus>(
    CloudSyncStatus.syncing,
  );
  static Future<void> _tail = Future.value();
  static Future<void> _uploads = Future.value();

  static String get accountLabel {
    if (!SupabaseService.isInitialized) return 'Cloud account unavailable';
    return Supabase.instance.client.auth.currentSession == null
        ? 'Sign-in required'
        : 'Cloud account connected';
  }

  static Future<void> _serialize(Future<void> Function() action) {
    final next = _tail.then((_) => action());
    _tail = next.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return next;
  }

  static Map<String, dynamic> _read(SharedPreferences prefs) =>
      jsonDecode(prefs.getString(_key) ?? '{}') as Map<String, dynamic>;

  static Future<void> _write(
    SharedPreferences prefs,
    Map<String, dynamic> jobs,
  ) async {
    if (!await prefs.setString(_key, jsonEncode(jobs))) {
      throw StateError('Could not persist cloud changes');
    }
  }

  static Future<void> restoreStatus() async {
    try {
      await SupabaseService.initialize();
      final prefs = await SharedPreferences.getInstance();
      final hasPending = _read(prefs).isNotEmpty;
      pending.value = hasPending;
      status.value = !SupabaseService.isInitialized
          ? CloudSyncStatus.signInRequired
          : hasPending
          ? CloudSyncStatus.pending
          : CloudSyncStatus.synced;
    } catch (_) {
      pending.value = true;
      status.value = CloudSyncStatus.pending;
    }
  }

  static Future<void> stage(
    String table,
    Map<String, Map<String, dynamic>?> changes,
  ) async {
    if (changes.isEmpty) return;
    try {
      await _serialize(() async {
        final prefs = await SharedPreferences.getInstance();
        final jobs = _read(prefs);
        final owner = SupabaseService.isInitialized
            ? Supabase.instance.client.auth.currentSession?.user.id
            : null;
        for (final entry in changes.entries) {
          jobs['${owner ?? ''}:$table:${entry.key}'] = {
            'table': table,
            'id': entry.key,
            'owner': owner,
            'data': entry.value,
          };
        }
        await _write(prefs, jobs);
        pending.value = true;
        status.value = CloudSyncStatus.pending;
      });
      unawaited(retry());
    } catch (_) {
      pending.value = true;
      status.value = CloudSyncStatus.pending;
    }
  }

  static Future<void> retry() {
    status.value = CloudSyncStatus.syncing;
    _uploads = _uploads.then((_) => _upload());
    return _uploads;
  }

  static Future<void> _upload() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_read(prefs).isEmpty) {
        status.value = SupabaseService.isInitialized
            ? CloudSyncStatus.synced
            : CloudSyncStatus.signInRequired;
        return;
      }
      final userId = await SupabaseService.requireUserId().timeout(
        const Duration(seconds: 12),
      );
      final client = Supabase.instance.client;
      final snapshot = _read(prefs);
      for (final key in snapshot.keys) {
        // Persist ownership before sending so retries cannot switch accounts.
        Map<String, dynamic>? job;
        await _serialize(() async {
          final jobs = _read(prefs);
          final current = jobs[key] as Map<String, dynamic>?;
          if (current == null ||
              (current['owner'] != null && current['owner'] != userId))
            return;
          current['owner'] = userId;
          await _write(prefs, jobs);
          job = current;
        });
        final item = job;
        if (item == null || client.auth.currentSession?.user.id != userId) {
          continue;
        }
        final name = item['table'] as String;
        final table = client.from(name);
        final data = item['data'] as Map<String, dynamic>?;
        try {
          if (name == 'save_custom_workout' && data != null) {
            await client
                .rpc<void>(name, params: data)
                .timeout(const Duration(seconds: 12));
          } else if (data == null) {
            await table
                .delete()
                .eq('user_id', userId)
                .eq('local_id', item['id'] as String)
                .timeout(const Duration(seconds: 12));
          } else {
            await table
                .upsert({
                  ...data,
                  'user_id': userId,
                  'local_id': item['id'],
                },
                  onConflict: 'user_id,local_id',
                  ignoreDuplicates: name == 'feature_feedback',
                )
                .timeout(const Duration(seconds: 12));
          }
        } catch (error) {
          _logUploadFailure(name, error);
          status.value = _isOfflineError(error)
              ? CloudSyncStatus.offline
              : CloudSyncStatus.signInRequired;
          continue;
        }
        await _serialize(() async {
          final jobs = _read(prefs);
          if (jsonEncode(jobs[key]) == jsonEncode(item)) {
            jobs.remove(key);
            await _write(prefs, jobs);
          }
          pending.value = jobs.isNotEmpty;
          status.value = jobs.isEmpty
              ? CloudSyncStatus.synced
              : CloudSyncStatus.pending;
        });
      }
    } catch (error) {
      _logUploadFailure('session or queue', error);
      pending.value = true;
      status.value = _isOfflineError(error)
          ? CloudSyncStatus.offline
          : CloudSyncStatus.signInRequired;
    }
  }

  static bool _isOfflineError(Object error) {
    final message = error.toString().toLowerCase();
    return message.contains('timeout') ||
        message.contains('socket') ||
        message.contains('network') ||
        message.contains('connection') ||
        message.contains('host lookup') ||
        message.contains('failed host lookup');
  }

  static void _logUploadFailure(String operation, Object error) {
    if (!kDebugMode) return;
    final code = switch (error) {
      PostgrestException(:final code) => code ?? 'no database code',
      AuthException(:final code) => code ?? 'no auth code',
      _ => error.runtimeType.toString(),
    };
    debugPrint('Supabase sync failed ($operation): $code');
  }
}
