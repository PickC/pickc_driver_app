import 'package:dio/dio.dart';
import '../models/lookup.dart';
import '../network/api_client.dart';

class LookupRepository {
  final ApiClient _apiClient;

  // Simple in-memory cache per session
  List<Lookup>? _vehicleTypes;
  List<Lookup>? _vehicleGroups;
  List<Lookup>? _cargoTypes;
  List<Lookup>? _loadingTypes;

  LookupRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  Future<List<Lookup>> getVehicleTypes() async {
    _vehicleTypes ??= await _fetch('master/lookups/vehicle-types');
    return _vehicleTypes!;
  }

  Future<List<Lookup>> getVehicleGroups() async {
    _vehicleGroups ??= await _fetch('master/lookups/vehicle-groups');
    return _vehicleGroups!;
  }

  Future<List<Lookup>> getCargoTypes() async {
    _cargoTypes ??= await _fetch('master/lookups/cargo-types');
    return _cargoTypes!;
  }

  Future<List<Lookup>> getLoadingTypes() async {
    _loadingTypes ??= await _fetch('master/lookups/loading-types');
    return _loadingTypes!;
  }

  Future<List<Lookup>> _fetch(String path) async {
    try {
      final response = await _apiClient.dio.get(path);
      final list = response.data as List<dynamic>;
      return list
          .map((e) => Lookup.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException {
      return [];
    }
  }
}
