class FeeTrendPoint {
  const FeeTrendPoint({required this.date, required this.amount});

  final String date;
  final double amount;

  factory FeeTrendPoint.fromJson(Map<String, dynamic> json) => FeeTrendPoint(
        date: (json['date'] ?? json['Date'] ?? '').toString(),
        amount: _toDouble(json['amount'] ?? json['Amount']),
      );
}

class DuesAgingData {
  const DuesAgingData({
    this.bucket0To30 = 0,
    this.bucket31To60 = 0,
    this.bucket61Plus = 0,
    this.totalPending = 0,
  });

  final double bucket0To30;
  final double bucket31To60;
  final double bucket61Plus;
  final double totalPending;

  factory DuesAgingData.fromJson(Map<String, dynamic> json) => DuesAgingData(
        bucket0To30: _toDouble(json['bucket0To30'] ?? json['Bucket0To30']),
        bucket31To60: _toDouble(json['bucket31To60'] ?? json['Bucket31To60']),
        bucket61Plus: _toDouble(json['bucket61Plus'] ?? json['Bucket61Plus']),
        totalPending: _toDouble(json['totalPending'] ?? json['TotalPending']),
      );
}

class StaffSummaryData {
  const StaffSummaryData({
    this.totalActiveStaff = 0,
    this.leavePendingCount = 0,
  });

  final int totalActiveStaff;
  final int leavePendingCount;

  factory StaffSummaryData.fromJson(Map<String, dynamic> json) =>
      StaffSummaryData(
        totalActiveStaff:
            _toInt(json['totalActiveStaff'] ?? json['TotalActiveStaff']),
        leavePendingCount:
            _toInt(json['leavePendingCount'] ?? json['LeavePendingCount']),
      );
}

class AdmissionFunnelData {
  const AdmissionFunnelData({
    this.inquiries = 0,
    this.registrations = 0,
    this.admissions = 0,
  });

  final int inquiries;
  final int registrations;
  final int admissions;

  factory AdmissionFunnelData.fromJson(Map<String, dynamic> json) =>
      AdmissionFunnelData(
        inquiries: _toInt(json['inquiries'] ?? json['Inquiries']),
        registrations: _toInt(json['registrations'] ?? json['Registrations']),
        admissions: _toInt(json['admissions'] ?? json['Admissions']),
      );
}

class AdminDashboardModel {
  const AdminDashboardModel({
    this.feeCollectionTrend = const [],
    this.duesAging = const DuesAgingData(),
    this.staffSummary = const StaffSummaryData(),
    this.admissionFunnel = const AdmissionFunnelData(),
    this.communicationVolumeThisMonth = 0,
  });

  final List<FeeTrendPoint> feeCollectionTrend;
  final DuesAgingData duesAging;
  final StaffSummaryData staffSummary;
  final AdmissionFunnelData admissionFunnel;
  final int communicationVolumeThisMonth;

  double get totalVolume =>
      feeCollectionTrend.fold<double>(0, (sum, p) => sum + p.amount);

  double get dailyAverage =>
      feeCollectionTrend.isEmpty ? 0 : totalVolume / feeCollectionTrend.length;

  double get peakCollection => feeCollectionTrend.fold<double>(
        0,
        (max, p) => p.amount > max ? p.amount : max,
      );

  factory AdminDashboardModel.fromJson(Map<String, dynamic> json) {
    final rawTrend = json['feeCollectionTrend'] ??
        json['FeeCollectionTrend'] ??
        const <dynamic>[];
    final trend = <FeeTrendPoint>[];
    if (rawTrend is List) {
      for (final entry in rawTrend) {
        if (entry is Map<String, dynamic>) {
          trend.add(FeeTrendPoint.fromJson(entry));
        }
      }
    }

    return AdminDashboardModel(
      feeCollectionTrend: trend,
      duesAging: DuesAgingData.fromJson(
        (json['duesAging'] ?? json['DuesAging']) as Map<String, dynamic>? ??
            const {},
      ),
      staffSummary: StaffSummaryData.fromJson(
        (json['staffSummary'] ?? json['StaffSummary'])
                as Map<String, dynamic>? ??
            const {},
      ),
      admissionFunnel: AdmissionFunnelData.fromJson(
        (json['admissionFunnel'] ?? json['AdmissionFunnel'])
                as Map<String, dynamic>? ??
            const {},
      ),
      communicationVolumeThisMonth: _toInt(
        json['communicationVolumeThisMonth'] ??
            json['CommunicationVolumeThisMonth'],
      ),
    );
  }
}

class PrincipalDashboardModel {
  const PrincipalDashboardModel({
    this.inquiriesToday = 0,
    this.registrationsMtd = 0,
    this.admissionsYtd = 0,
    this.studentAttendancePct = 0,
    this.staffAttendancePct = 0,
    this.collectedToday = 0,
    this.totalOutstandingDues = 0,
    this.overdueDues = 0,
    this.upcomingExams = 0,
    this.publishedResults = 0,
    this.leavePendingCount = 0,
  });

  final int inquiriesToday;
  final int registrationsMtd;
  final int admissionsYtd;
  final double studentAttendancePct;
  final double staffAttendancePct;
  final double collectedToday;
  final double totalOutstandingDues;
  final double overdueDues;
  final int upcomingExams;
  final int publishedResults;
  final int leavePendingCount;

  factory PrincipalDashboardModel.fromJson(Map<String, dynamic> json) {
    final admissions =
        (json['admissions'] ?? json['Admissions']) as Map<String, dynamic>? ??
            const {};
    final attendance = (json['attendanceToday'] ?? json['AttendanceToday'])
            as Map<String, dynamic>? ??
        const {};
    final fee = (json['fee'] ?? json['Fee']) as Map<String, dynamic>? ??
        const {};
    final exams = (json['exams'] ?? json['Exams']) as Map<String, dynamic>? ??
        const {};

    return PrincipalDashboardModel(
      inquiriesToday:
          _toInt(admissions['inquiriesToday'] ?? admissions['InquiriesToday']),
      registrationsMtd: _toInt(
        admissions['registrationsMtd'] ?? admissions['RegistrationsMtd'],
      ),
      admissionsYtd:
          _toInt(admissions['admissionsYtd'] ?? admissions['AdmissionsYtd']),
      studentAttendancePct:
          _toDouble(attendance['studentPct'] ?? attendance['StudentPct']),
      staffAttendancePct:
          _toDouble(attendance['staffPct'] ?? attendance['StaffPct']),
      collectedToday: _toDouble(fee['collectedToday'] ?? fee['CollectedToday']),
      totalOutstandingDues: _toDouble(
        fee['totalOutstandingDues'] ?? fee['TotalOutstandingDues'],
      ),
      overdueDues: _toDouble(fee['overdueDues'] ?? fee['OverdueDues']),
      upcomingExams:
          _toInt(exams['upcomingCount'] ?? exams['UpcomingCount']),
      publishedResults: _toInt(
        exams['publishedResultsCount'] ?? exams['PublishedResultsCount'],
      ),
      leavePendingCount:
          _toInt(json['leavePendingCount'] ?? json['LeavePendingCount']),
    );
  }
}

int _toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

double _toDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}
