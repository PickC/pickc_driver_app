class Trip {
  final String tripID;
  final String? tripDate;
  final String? customerMobile;
  final String driverID;
  final String vehicleNo;
  final int? vehicleType;
  final int? vehicleGroup;
  final String locationFrom;
  final String locationTo;
  final double? distance;
  final String? startTime;
  final String? endTime;
  final int? tripMinutes;
  final int? waitingMinutes;
  final String? totalWeight;
  final String? cargoDescription;
  final String? remarks;
  final double? latitude;
  final double? longitude;
  final double? tripEndLat;
  final double? tripEndLong;
  final double? distanceTravelled;
  final String? bookingNo;

  const Trip({
    required this.tripID,
    this.tripDate,
    this.customerMobile,
    required this.driverID,
    required this.vehicleNo,
    this.vehicleType,
    this.vehicleGroup,
    required this.locationFrom,
    required this.locationTo,
    this.distance,
    this.startTime,
    this.endTime,
    this.tripMinutes,
    this.waitingMinutes,
    this.totalWeight,
    this.cargoDescription,
    this.remarks,
    this.latitude,
    this.longitude,
    this.tripEndLat,
    this.tripEndLong,
    this.distanceTravelled,
    this.bookingNo,
  });

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
        tripID: json['tripID'] as String? ?? '',
        tripDate: json['tripDate'] as String?,
        customerMobile: json['customerMobile'] as String?,
        driverID: json['driverID'] as String? ?? '',
        vehicleNo: json['vehicleNo'] as String? ?? '',
        vehicleType: json['vehicleType'] as int?,
        vehicleGroup: json['vehicleGroup'] as int?,
        locationFrom: json['locationFrom'] as String? ?? '',
        locationTo: json['locationTo'] as String? ?? '',
        distance: (json['distance'] as num?)?.toDouble(),
        startTime: json['startTime'] as String?,
        endTime: json['endTime'] as String?,
        tripMinutes: json['tripMinutes'] as int?,
        waitingMinutes: json['waitingMinutes'] as int?,
        totalWeight: json['totalWeight'] as String?,
        cargoDescription: json['cargoDescription'] as String?,
        remarks: json['remarks'] as String?,
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
        tripEndLat: (json['tripEndLat'] as num?)?.toDouble(),
        tripEndLong: (json['tripEndLong'] as num?)?.toDouble(),
        distanceTravelled: (json['distanceTravelled'] as num?)?.toDouble(),
        bookingNo: json['bookingNo'] as String?,
      );
}

class StartTripRequest {
  final String customerMobile;
  final String driverID;
  final String vehicleNo;
  final int vehicleType;
  final int vehicleGroup;
  final String locationFrom;
  final String locationTo;
  final double distance;
  final int waitingMinutes;
  final String totalWeight;
  final String cargoDescription;
  final String remarks;
  final double latitude;
  final double longitude;
  final String bookingNo;

  const StartTripRequest({
    required this.customerMobile,
    required this.driverID,
    required this.vehicleNo,
    required this.vehicleType,
    required this.vehicleGroup,
    required this.locationFrom,
    required this.locationTo,
    required this.distance,
    required this.waitingMinutes,
    required this.totalWeight,
    required this.cargoDescription,
    this.remarks = '',
    required this.latitude,
    required this.longitude,
    required this.bookingNo,
  });

  Map<String, dynamic> toJson() => {
        'tripID': '',
        'customerMobile': customerMobile,
        'driverID': driverID,
        'vehicleNo': vehicleNo,
        'vehicleType': vehicleType,
        'vehicleGroup': vehicleGroup,
        'locationFrom': locationFrom,
        'locationTo': locationTo,
        'distance': distance,
        'waitingMinutes': waitingMinutes,
        'totalWeight': totalWeight,
        'cargoDescription': cargoDescription,
        'remarks': remarks,
        'latitude': latitude,
        'longitude': longitude,
        'bookingNo': bookingNo,
      };
}

class EndTripRequest {
  final String tripID;
  final double tripEndLat;
  final double tripEndLong;
  final double distanceTravelled;
  final int tripMinutes;

  const EndTripRequest({
    required this.tripID,
    required this.tripEndLat,
    required this.tripEndLong,
    required this.distanceTravelled,
    required this.tripMinutes,
  });

  Map<String, dynamic> toJson() => {
        'tripID': tripID,
        'tripEndLat': tripEndLat,
        'tripEndLong': tripEndLong,
        'distanceTravelled': distanceTravelled,
        'tripMinutes': tripMinutes,
      };
}

class TripMonitorRequest {
  final String driverID;
  final String tripID;
  final String vehicleNo;
  final double latitude;
  final double longitude;
  final int tripType; // 0=to pickup, 1=in transit, 2=returning

  const TripMonitorRequest({
    required this.driverID,
    required this.tripID,
    required this.vehicleNo,
    required this.latitude,
    required this.longitude,
    required this.tripType,
  });

  Map<String, dynamic> toJson() => {
        'driverID': driverID,
        'tripID': tripID,
        'vehicleNo': vehicleNo,
        'latitude': latitude,
        'longitude': longitude,
        'tripType': tripType,
      };
}
