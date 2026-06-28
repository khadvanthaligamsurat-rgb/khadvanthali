import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/result_model.dart';

class ResultService {
  final _client = Supabase.instance.client;
  static const _table = 'results';

  Future<List<ResultModel>> getResults({
    int? year,
    String? standard,
    int limit = 20,
  }) async {
    var query = _client.from(_table).select().eq('is_public', true);

    if (year != null) {
      query = query.eq('year', year);
    }
    if (standard != null && standard.isNotEmpty) {
      query = query.eq('standard', standard);
    }

    final response = await query
        .order('created_at', ascending: false)
        .limit(limit);
    return response
        .map((e) => ResultModel.fromJson(e))
        .toList();
  }

  Future<ResultModel> uploadResult(ResultModel result) async {
    final data = result.toJson()..remove('id');
    final response = await _client.from(_table).insert(data).select().single();
    return ResultModel.fromJson(response);
  }

  Future<ResultModel> updateResult(ResultModel result) async {
    final response = await _client
        .from(_table)
        .update(result.toJson())
        .eq('id', result.id)
        .select()
        .single();
    return ResultModel.fromJson(response);
  }

  Future<void> deleteResult(String id) async {
    await _client.from(_table).delete().eq('id', id);
  }

  Future<ResultModel> getResultById(String id) async {
    final response = await _client.from(_table).select().eq('id', id).single();
    return ResultModel.fromJson(response);
  }

  Future<List<ResultModel>> getRankings({
    required int year,
    String? standard,
  }) async {
    var query = _client
        .from(_table)
        .select()
        .eq('is_public', true)
        .eq('year', year);

    if (standard != null && standard.isNotEmpty) {
      query = query.eq('standard', standard);
    }

    final response = await query.order('percentage', ascending: false);
    return response
        .map((e) => ResultModel.fromJson(e))
        .toList();
  }

  Future<List<ResultModel>> getAllTimeRankings({int limit = 10}) async {
    final response = await _client
        .from(_table)
        .select()
        .eq('is_public', true)
        .order('percentage', ascending: false)
        .limit(limit);
    return response.map((e) => ResultModel.fromJson(e)).toList();
  }
}
