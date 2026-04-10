import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../models/invoice.dart';

class BillingRepository {
  final ApiClient _apiClient;

  BillingRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  Future<void> createInvoice(CreateInvoiceRequest request) async {
    try {
      await _apiClient.dio.post('billing/invoices', data: request.toJson());
    } on DioException catch (e) {
      throw _message(e, 'Failed to create invoice');
    }
  }

  Future<void> payInvoice(PayInvoiceRequest request) async {
    try {
      await _apiClient.dio.put('billing/invoices/pay', data: request.toJson());
    } on DioException catch (e) {
      throw _message(e, 'Failed to mark invoice as paid');
    }
  }

  Future<PaymentSummary> getPaymentSummary(String driverId) async {
    try {
      final response =
          await _apiClient.dio.get('billing/drivers/$driverId/summary');
      return PaymentSummary.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _message(e, 'Failed to load payment summary');
    }
  }

  /// Returns raw JSON list — each entry is a payment record
  Future<List<Map<String, dynamic>>> getPaymentHistory(String driverId) async {
    try {
      final response =
          await _apiClient.dio.get('billing/drivers/$driverId/payments');
      final list = response.data as List<dynamic>;
      return list.cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      throw _message(e, 'Failed to load payment history');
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
