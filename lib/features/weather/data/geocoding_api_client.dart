import 'package:dio/dio.dart';
import '../domain/location_model.dart';

class GeocodingApiClient {
  final Dio dio;

  GeocodingApiClient({required this.dio});

  Future<List<LocationModel>> searchCity(String query) async {
    const url = 'https://geocoding-api.open-meteo.com/v1/search';
    final response = await dio.get(url, queryParameters: {
      'name': query,
      'count': 5,
      'language': 'en',
      'format': 'json',
    });
    
    if (response.data['results'] == null) {
      return [];
    }

    final results = response.data['results'] as List;
    return results.map((json) => LocationModel.fromJson(json)).toList();
  }
}
