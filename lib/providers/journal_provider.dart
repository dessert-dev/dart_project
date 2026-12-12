import 'dart:collection';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/journal_entry.dart';
import '../services/local_storage.dart';

/// A removed entry with its old index (for UNDO).
class RemovedEntry {
  final JournalEntry entry;
  final int index;

  const RemovedEntry(this.entry, this.index);
}

/// The photo diary (LAB 13), saved as a JSON string after every change
/// (same approach as NotesProvider).
class JournalProvider extends ChangeNotifier {
  final SharedPreferences _prefs;
  final List<JournalEntry> _entries = [];

  JournalProvider(this._prefs) {
    _load();
  }

  UnmodifiableListView<JournalEntry> get entries =>
      UnmodifiableListView(_entries);

  void _load() {
    final raw = _prefs.getString(LocalStorage.journalEntries);
    if (raw == null) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        _entries.addAll(
          decoded.whereType<Map<String, dynamic>>().map(JournalEntry.fromJson),
        );
      }
    } catch (_) {
      _entries.clear(); // corrupt JSON: start with an empty diary, no crash
    }
  }

  Future<void> _save() => _prefs.setString(
        LocalStorage.journalEntries,
        jsonEncode(_entries.map((e) => e.toJson()).toList()),
      );

  /// "2026-12-12 14:05", without extra packages.
  static String formatDate(DateTime d) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
  }

  /// Prepends the entry (newest first) and saves.
  void add(JournalEntry entry) {
    _entries.insert(0, entry);
    notifyListeners();
    _save();
  }

  /// Removes the entry and saves right away. Returns it for UNDO (or null).
  RemovedEntry? remove(String id) {
    final i = _entries.indexWhere((e) => e.id == id);
    if (i == -1) return null;
    final removed = RemovedEntry(_entries.removeAt(i), i);
    notifyListeners();
    _save();
    return removed;
  }

  /// UNDO for [remove]: puts the entry back at its old index.
  void restore(JournalEntry entry, int index) {
    if (_entries.any((e) => e.id == entry.id)) return;
    _entries.insert(index > _entries.length ? _entries.length : index, entry);
    notifyListeners();
    _save();
  }
}
