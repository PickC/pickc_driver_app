import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../models/driver_invoice.dart';

class AccountsRepository {
  final ApiClient _apiClient;

  AccountsRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  Future<DriverSummary> getDriverSummary(String driverId) async {
    try {
      final response =
          await _apiClient.dio.get('billing/drivers/$driverId/summary');
      return DriverSummary.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _message(e, 'Failed to load summary');
    }
  }

  Future<List<DriverInvoice>> getDriverInvoices(String driverId) async {
    try {
      final response =
          await _apiClient.dio.get('billing/drivers/$driverId/invoices');
      final list = response.data as List<dynamic>;
      return list
          .map((e) => DriverInvoice.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _message(e, 'Failed to load invoices');
    }
  }

  String _message(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['message'] != null) {
      return data['message'] as String;
    }
    return fallback;
  }
}
