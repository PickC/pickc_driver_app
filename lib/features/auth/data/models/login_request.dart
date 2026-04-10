class LoginRequest {
  final String driverId;
  final String password;
  final double? latitude;
  final double? longitude;

  const LoginRequest({
    required this.driverId,
    required this.password,
    this.latitude,
    this.longitude,
  });

  Map<String, dynamic> toJson() => {
        'driverId': driverId,
        'password': password,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      };
}
