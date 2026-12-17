class BusRecord {
  final String busNo;
  final String routeName;
  final String driverName;
  final DateTime entryTime;
  final DateTime? exitTime;

  BusRecord({
    required this.busNo,
    required this.routeName,
    required this.driverName,
    required this.entryTime,
    this.exitTime,
  });

  // Data ko save karne ke liye Map
  Map<String, dynamic> toJson() => {
    'busNo': busNo,
    'routeName': routeName,
    'driverName': driverName,
    'entryTime': entryTime.toIso8601String(),
    'exitTime': exitTime?.toIso8601String(),
  };

  // Data ko wapas load karne ke liye
  factory BusRecord.fromJson(Map<String, dynamic> json) => BusRecord(
    busNo: json['busNo'],
    routeName: json['routeName'],
    driverName: json['driverName'],
    entryTime: DateTime.parse(json['entryTime']),
    exitTime: json['exitTime'] != null ? DateTime.parse(json['exitTime']) : null,
  );
}