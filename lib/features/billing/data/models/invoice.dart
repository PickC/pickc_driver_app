class CreateInvoiceRequest {
  final String tripID;
  final double tripAmount;
  final double taxAmount;
  final double tipAmount;
  final double totalAmount;
  final int paymentType; // 1=Cash, 2=Online/UPI, 3=Wallet
  final String bookingNo;

  const CreateInvoiceRequest({
    required this.tripID,
    required this.tripAmount,
    required this.taxAmount,
    required this.tipAmount,
    required this.totalAmount,
    required this.paymentType,
    required this.bookingNo,
  });

  Map<String, dynamic> toJson() => {
        'invoiceNo': '',
        'tripID': tripID,
        'tripAmount': tripAmount,
        'taxAmount': taxAmount,
        'tipAmount': tipAmount,
        'totalAmount': totalAmount,
        'paymentType': paymentType,
        'bookingNo': bookingNo,
      };
}

class PayInvoiceRequest {
  final String invoiceNo;
  final String tripID;
  final double paidAmount;

  const PayInvoiceRequest({
    required this.invoiceNo,
    required this.tripID,
    required this.paidAmount,
  });

  Map<String, dynamic> toJson() => {
        'invoiceNo': invoiceNo,
        'tripID': tripID,
        'paidAmount': paidAmount,
      };
}

class PaymentSummary {
  final double currentBalance;
  final double todaySummary;
  final int todayBookings;
  final double todayPayment;
  final double lastPayment;

  const PaymentSummary({
    required this.currentBalance,
    required this.todaySummary,
    required this.todayBookings,
    required this.todayPayment,
    required this.lastPayment,
  });

  factory PaymentSummary.fromJson(Map<String, dynamic> json) => PaymentSummary(
        currentBalance: (json['currentBalance'] as num?)?.toDouble() ?? 0,
        todaySummary: (json['todaySummary'] as num?)?.toDouble() ?? 0,
        todayBookings: json['todayBookings'] as int? ?? 0,
        todayPayment: (json['todayPayment'] as num?)?.toDouble() ?? 0,
        lastPayment: (json['lastPayment'] as num?)?.toDouble() ?? 0,
      );
}
