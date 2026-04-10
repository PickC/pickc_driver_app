class DriverInvoice {
  final String invoiceNo;
  final String tripID;
  final String bookingNo;
  final DateTime tripDate;
  final String locationFrom;
  final String locationTo;
  final double totalAmount;
  final int paymentType; // 1=Cash, 2=Online/UPI, 3=Wallet/Credit
  final bool isPaid;

  const DriverInvoice({
    required this.invoiceNo,
    required this.tripID,
    required this.bookingNo,
    required this.tripDate,
    required this.locationFrom,
    required this.locationTo,
    required this.totalAmount,
    required this.paymentType,
    required this.isPaid,
  });

  factory DriverInvoice.fromJson(Map<String, dynamic> json) => DriverInvoice(
        invoiceNo: json['invoiceNo'] as String? ?? '',
        tripID: json['tripID'] as String? ?? '',
        bookingNo: json['bookingNo'] as String? ?? '',
        tripDate: json['tripDate'] != null
            ? DateTime.tryParse(json['tripDate'] as String) ?? DateTime.now()
            : DateTime.now(),
        locationFrom: json['locationFrom'] as String? ?? '',
        locationTo: json['locationTo'] as String? ?? '',
        totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
        paymentType: (json['paymentType'] as num?)?.toInt() ?? 0,
        isPaid: json['isPaid'] as bool? ?? false,
      );

  String get paymentLabel {
    switch (paymentType) {
      case 1:
        return 'Cash';
      case 2:
        return 'Online';
      case 3:
        return 'Wallet';
      default:
        return 'Other';
    }
  }
}

class DriverSummary {
  final double currentBalance;
  final double todaySummary;
  final int todayBookings;
  final double todayPayment;
  final double lastPayment;

  const DriverSummary({
    required this.currentBalance,
    required this.todaySummary,
    required this.todayBookings,
    required this.todayPayment,
    required this.lastPayment,
  });

  factory DriverSummary.fromJson(Map<String, dynamic> json) => DriverSummary(
        currentBalance: (json['currentBalance'] as num?)?.toDouble() ?? 0.0,
        todaySummary: (json['todaySummary'] as num?)?.toDouble() ?? 0.0,
        todayBookings: (json['todayBookings'] as num?)?.toInt() ?? 0,
        todayPayment: (json['todayPayment'] as num?)?.toDouble() ?? 0.0,
        lastPayment: (json['lastPayment'] as num?)?.toDouble() ?? 0.0,
      );
}
