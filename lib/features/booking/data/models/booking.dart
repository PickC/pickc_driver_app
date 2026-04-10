class Booking {
  final String bookingNo;
  final String bookingDate;
  final String locationFrom;
  final String locationTo;
  final double? latitude;
  final double? longitude;
  final double? toLatitude;
  final double? toLongitude;
  final String? cargoDescription;
  final String? vehicleGroup;
  final String? vehicleType;
  final String? cargoType;
  final String? payLoad;
  final String? remarks;
  final String? customerMobile;
  final bool isConfirm;
  final bool isCancel;
  final bool isComplete;
  final String? driverID;
  final String? vehicleNo;
  final String? receiverMobileNo;

  const Booking({
    required this.bookingNo,
    required this.bookingDate,
    required this.locationFrom,
    required this.locationTo,
    this.latitude,
    this.longitude,
    this.toLatitude,
    this.toLongitude,
    this.cargoDescription,
    this.vehicleGroup,
    this.vehicleType,
    this.cargoType,
    this.payLoad,
    this.remarks,
    this.customerMobile,
    required this.isConfirm,
    required this.isCancel,
    required this.isComplete,
    this.driverID,
    this.vehicleNo,
    this.receiverMobileNo,
  });

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
        bookingNo: json['bookingNo'] as String? ?? '',
        bookingDate: json['bookingDate'] as String? ?? '',
        locationFrom: json['locationFrom'] as String? ?? '',
        locationTo: json['locationTo'] as String? ?? '',
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
        toLatitude: (json['toLatitude'] as num?)?.toDouble(),
        toLongitude: (json['toLongitude'] as num?)?.toDouble(),
        cargoDescription: json['cargoDescription'] as String?,
        vehicleGroup: json['vehicleGroup']?.toString(),
        vehicleType: json['vehicleType']?.toString(),
        cargoType: json['cargoType']?.toString(),
        payLoad: json['payLoad'] as String?,
        remarks: json['remarks'] as String?,
        customerMobile: json['customerMobile'] as String?,
        isConfirm: json['isConfirm'] as bool? ?? false,
        isCancel: json['isCancel'] as bool? ?? false,
        isComplete: json['isComplete'] as bool? ?? false,
        driverID: json['driverID'] as String?,
        vehicleNo: json['vehicleNo'] as String?,
        receiverMobileNo: json['receiverMobileNo'] as String?,
      );
}

class BookingConfirmRequest {
  final String bookingNo;
  final String driverID;
  final String vehicleNo;

  const BookingConfirmRequest({
    required this.bookingNo,
    required this.driverID,
    required this.vehicleNo,
  });

  Map<String, dynamic> toJson() => {
        'bookingNo': bookingNo,
        'driverID': driverID,
        'vehicleNo': vehicleNo,
      };
}

class BookingCancelRequest {
  final String bookingNo;
  final String driverID;
  final String cancelRemarks;

  const BookingCancelRequest({
    required this.bookingNo,
    required this.driverID,
    required this.cancelRemarks,
  });

  Map<String, dynamic> toJson() => {
        'bookingNo': bookingNo,
        'driverID': driverID,
        'cancelRemarks': cancelRemarks,
      };
}
