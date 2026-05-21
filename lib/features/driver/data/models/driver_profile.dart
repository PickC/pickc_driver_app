class DriverProfile {
  final String driverID;
  final String driverName;
  final String vehicleNo;
  final String mobileNo;
  final String? phoneNo;
  final String? licenseNo;
  final bool status;
  final String operatorID;
  final bool isVerified;
  final String? fatherName;
  final DateTime? dateOfBirth;
  final String? placeOfBirth;
  final int? gender;
  final int? maritialStatus;
  final String? panNo;
  final String? aadharCardNo;
  final String? nationality;
  final String? vehicleRCNo;
  final int? vehicleType;       // 1300=Open, 1301=Closed
  final String? vehicleTypeName; // "Open" or "Closed"
  final int? vehicleGroup;       // 1000=Mini, 1001=Small, 1002=Medium, 1003=Large
  final String? vehicleGroupName; // "Mini", "Small", "Medium", "Large"

  const DriverProfile({
    required this.driverID,
    required this.driverName,
    required this.vehicleNo,
    required this.mobileNo,
    this.phoneNo,
    this.licenseNo,
    required this.status,
    required this.operatorID,
    required this.isVerified,
    this.fatherName,
    this.dateOfBirth,
    this.placeOfBirth,
    this.gender,
    this.maritialStatus,
    this.panNo,
    this.aadharCardNo,
    this.nationality,
    this.vehicleRCNo,
    this.vehicleType,
    this.vehicleTypeName,
    this.vehicleGroup,
    this.vehicleGroupName,
  });

  factory DriverProfile.fromJson(Map<String, dynamic> json) => DriverProfile(
        driverID: json['driverID'] as String,
        driverName: json['driverName'] as String,
        vehicleNo: json['vehicleNo'] as String,
        mobileNo: json['mobileNo'] as String,
        phoneNo: json['phoneNo'] as String?,
        licenseNo: json['licenseNo'] as String?,
        status: json['status'] as bool,
        operatorID: json['operatorID'] as String,
        isVerified: json['isVerified'] as bool,
        fatherName: json['fatherName'] as String?,
        dateOfBirth: json['dateOfBirth'] != null
            ? DateTime.tryParse(json['dateOfBirth'] as String)
            : null,
        placeOfBirth: json['placeOfBirth'] as String?,
        gender: json['gender'] as int?,
        maritialStatus: json['maritialStatus'] as int?,
        panNo: json['panNo'] as String?,
        aadharCardNo: json['aadharCardNo'] as String?,
        nationality: json['nationality'] as String?,
        vehicleRCNo: json['vehicleRCNo'] as String?,
        vehicleType: (json['vehicleType'] as num?)?.toInt(),
        vehicleTypeName: json['vehicleTypeName'] as String?,
        vehicleGroup: (json['vehicleGroup'] as num?)?.toInt(),
        vehicleGroupName: json['vehicleGroupName'] as String?,
      );
}
