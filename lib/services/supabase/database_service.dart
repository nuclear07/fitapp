import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'supabase_config.dart';

/// Generic Database CRUD service for any table (Supabase).
class DatabaseService {
  final bool useMockData;
  SupabaseClient? _supabase;

  /// In-memory mock store: collection -> {docId -> data}.
  final Map<String, Map<String, Map<String, dynamic>>> _mockStore = {};

  DatabaseService({this.useMockData = true}) {
    if (!useMockData) {
      _supabase = Supabase.instance.client;
    }
  }

  // ---------------------------------------------------------------------------
  // CREATE
  // ---------------------------------------------------------------------------

  /// Adds a document to [collection]. Returns the generated document ID.
  Future<String> addDocument({
    required String collection,
    required Map<String, dynamic> data,
  }) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 200));
      final id = 'mock_${DateTime.now().millisecondsSinceEpoch}_${_mockStore[collection]?.length ?? 0}';
      _mockStore.putIfAbsent(collection, () => {});
      _mockStore[collection]![id] = {...data, '_createdAt': DateTime.now().toIso8601String()};
      return id;
    }

    final response = await _supabase!
        .from(collection)
        .insert({...data, 'created_at': DateTime.now().toIso8601String()})
        .select('id')
        .single();
    
    return response['id'].toString();
  }

  /// Sets (creates or overwrites) a document with a specific [docId].
  Future<void> setDocument({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
    bool merge = true,
  }) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 150));
      _mockStore.putIfAbsent(collection, () => {});
      if (merge && _mockStore[collection]!.containsKey(docId)) {
        _mockStore[collection]![docId]!.addAll(data);
      } else {
        _mockStore[collection]![docId] = {...data};
      }
      return;
    }

    // In Supabase, upsert handles merge if we provide the primary key.
    await _supabase!.from(collection).upsert({
      ...data,
      'id': docId,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  // ---------------------------------------------------------------------------
  // READ
  // ---------------------------------------------------------------------------

  /// Gets a single document by [docId]. Returns null if not found.
  Future<Map<String, dynamic>?> getDocument({
    required String collection,
    required String docId,
  }) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 100));
      return _mockStore[collection]?[docId];
    }

    try {
      final data = await _supabase!
          .from(collection)
          .select()
          .eq('id', docId)
          .maybeSingle();
      return data;
    } catch (_) {
      return null;
    }
  }

  /// Returns all documents in [collection].
  Future<List<MapEntry<String, Map<String, dynamic>>>> getCollection({
    required String collection,
    String? orderBy,
    bool descending = false,
    int? limit,
  }) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 200));
      final docs = _mockStore[collection]?.entries.toList() ?? [];
      if (orderBy != null) {
        docs.sort((a, b) {
          final aVal = a.value[orderBy];
          final bVal = b.value[orderBy];
          if (aVal == null || bVal == null) return 0;
          final cmp = Comparable.compare(aVal as Comparable, bVal as Comparable);
          return descending ? -cmp : cmp;
        });
      }
      if (limit != null && docs.length > limit) {
        return docs.sublist(0, limit);
      }
      return docs;
    }

    dynamic query = _supabase!.from(collection).select();
    if (orderBy != null) {
      query = query.order(orderBy, ascending: !descending);
    }
    if (limit != null) {
      query = query.limit(limit);
    }

    final List<dynamic> data = await query;
    return data.map((d) {
      final map = d as Map<String, dynamic>;
      return MapEntry(map['id'].toString(), map);
    }).toList();
  }

  /// Query documents where [field] equals [value].
  Future<List<MapEntry<String, Map<String, dynamic>>>> queryDocuments({
    required String collection,
    required String field,
    required dynamic value,
    String? orderBy,
    bool descending = false,
    int? limit,
  }) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 150));
      final docs = (_mockStore[collection]?.entries ?? <MapEntry<String, Map<String, dynamic>>>[])
          .where((e) => e.value[field] == value)
          .toList();
      if (orderBy != null) {
        docs.sort((a, b) {
          final aVal = a.value[orderBy];
          final bVal = b.value[orderBy];
          if (aVal == null || bVal == null) return 0;
          final cmp = Comparable.compare(aVal as Comparable, bVal as Comparable);
          return descending ? -cmp : cmp;
        });
      }
      if (limit != null && docs.length > limit) {
        return docs.sublist(0, limit);
      }
      return docs;
    }

    dynamic query = _supabase!.from(collection).select().eq(field, value);
    if (orderBy != null) {
      query = query.order(orderBy, ascending: !descending);
    }
    if (limit != null) {
      query = query.limit(limit);
    }

    final List<dynamic> data = await query;
    return data.map((d) {
      final map = d as Map<String, dynamic>;
      return MapEntry(map['id'].toString(), map);
    }).toList();
  }

  /// Query documents where [field] is in [values] list.
  Future<List<MapEntry<String, Map<String, dynamic>>>> queryWhereIn({
    required String collection,
    required String field,
    required List<dynamic> values,
  }) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 150));
      return (_mockStore[collection]?.entries ?? <MapEntry<String, Map<String, dynamic>>>[])
          .where((e) => values.contains(e.value[field]))
          .toList();
    }

    final List<dynamic> data = await _supabase!
        .from(collection)
        .select()
        .inFilter(field, values);

    return data.map((d) {
      final map = d as Map<String, dynamic>;
      return MapEntry(map['id'].toString(), map);
    }).toList();
  }

  /// Query documents where [field] is >= [start] and <= [end].
  Future<List<MapEntry<String, Map<String, dynamic>>>> queryRange({
    required String collection,
    required String field,
    required dynamic start,
    required dynamic end,
    String? orderBy,
    bool descending = false,
  }) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 150));
      return (_mockStore[collection]?.entries ?? <MapEntry<String, Map<String, dynamic>>>[])
          .where((e) {
        final val = e.value[field];
        if (val == null) return false;
        return val.compareTo(start) >= 0 &&
            val.compareTo(end) <= 0;
      }).toList();
    }

    dynamic query = _supabase!
        .from(collection)
        .select()
        .gte(field, start)
        .lte(field, end);
    if (orderBy != null) {
      query = query.order(orderBy, ascending: !descending);
    }
    
    final List<dynamic> data = await query;
    return data.map((d) {
      final map = d as Map<String, dynamic>;
      return MapEntry(map['id'].toString(), map);
    }).toList();
  }

  /// Returns a real-time stream of a single document.
  Stream<Map<String, dynamic>?> documentStream({
    required String collection,
    required String docId,
  }) {
    if (useMockData) {
      return Stream.value(_mockStore[collection]?[docId]);
    }
    return _supabase!
        .from(collection)
        .stream(primaryKey: ['id'])
        .eq('id', docId)
        .map((list) => list.isNotEmpty ? list.first : null);
  }

  /// Returns a real-time stream of all documents in a collection.
  Stream<List<MapEntry<String, Map<String, dynamic>>>> collectionStream({
    required String collection,
    String? orderBy,
    bool descending = false,
  }) {
    if (useMockData) {
      final docs = _mockStore[collection]?.entries.toList() ?? [];
      return Stream.value(docs);
    }

    dynamic stream = _supabase!.from(collection).stream(primaryKey: ['id']);
    if (orderBy != null) {
      stream = stream.order(orderBy, ascending: !descending);
    }
    
    return stream.map(
      (list) => list.map((d) => MapEntry(d['id'].toString(), d)).toList(),
    );
  }

  // ---------------------------------------------------------------------------
  // UPDATE
  // ---------------------------------------------------------------------------

  /// Updates specific fields in a document.
  Future<void> updateDocument({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
  }) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 150));
      if (_mockStore[collection]?.containsKey(docId) == true) {
        _mockStore[collection]![docId]!.addAll({
          ...data,
          '_updatedAt': DateTime.now().toIso8601String(),
        });
      }
      return;
    }

    await _supabase!.from(collection).update({
      ...data,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', docId);
  }

  // ---------------------------------------------------------------------------
  // DELETE
  // ---------------------------------------------------------------------------

  /// Deletes a document.
  Future<void> deleteDocument({
    required String collection,
    required String docId,
  }) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 100));
      _mockStore[collection]?.remove(docId);
      return;
    }

    await _supabase!.from(collection).delete().eq('id', docId);
  }

  /// Deletes all documents matching a query.
  Future<void> deleteWhere({
    required String collection,
    required String field,
    required dynamic value,
  }) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 200));
      _mockStore[collection]
          ?.removeWhere((_, doc) => doc[field] == value);
      return;
    }

    await _supabase!.from(collection).delete().eq(field, value);
  }

  // ---------------------------------------------------------------------------
  // BATCH / TRANSACTION
  // ---------------------------------------------------------------------------

  /// Performs a batch write of multiple set operations.
  Future<void> batchSet({
    required String collection,
    required Map<String, Map<String, dynamic>> documents,
  }) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 300));
      _mockStore.putIfAbsent(collection, () => {});
      _mockStore[collection]!.addAll(documents);
      return;
    }

    final rows = documents.entries.map((e) => {
      ...e.value,
      'id': e.key,
    }).toList();
    
    await _supabase!.from(collection).upsert(rows);
  }

  /// Counts documents in a collection.
  Future<int> countDocuments({
    required String collection,
    String? field,
    dynamic value,
  }) async {
    if (useMockData) {
      if (field != null && value != null) {
        return (_mockStore[collection]?.values ?? [])
            .where((doc) => doc[field] == value)
            .length;
      }
      return _mockStore[collection]?.length ?? 0;
    }

    dynamic query = _supabase!.from(collection);
    if (field != null && value != null) {
      query = query.select('id').eq(field, value);
    } else {
      query = query.select('id');
    }
    final response = await query;
    return response.length;
  }

  /// Seeds mock data (useful for demo mode initialization).
  void seedMockData(String collection, Map<String, Map<String, dynamic>> data) {
    _mockStore.putIfAbsent(collection, () => {});
    _mockStore[collection]!.addAll(data);
  }
}

// ---------------------------------------------------------------------------
// Riverpod Provider
// ---------------------------------------------------------------------------

final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService(useMockData: SupabaseConfig.useMockData);
});

