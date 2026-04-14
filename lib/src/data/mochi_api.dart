import 'package:dio/dio.dart';
import 'package:mochioboy/src/data/models_api.dart';


class MochiApi {
  final Dio _dio;

  MochiApi(String baseUrl)
      : _dio = Dio(BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 5),
        ));

  Future<MochiState> getState() async {
    final res = await _dio.get('/api/state');
    return MochiState.fromJson(res.data as Map<String, dynamic>);
  }

  Future<List<TempPoint>> getTempHistory({int minutes = 60}) async {
    final res = await _dio.get(
      '/api/temperature/history',
      queryParameters: {'minutes': minutes},
    );
    final data = res.data as Map<String, dynamic>;
    final points = (data['points'] as List<dynamic>? ?? []);
    return points
        .map((e) => TempPoint.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}