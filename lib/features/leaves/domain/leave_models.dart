class LeaveTypeItem {
  const LeaveTypeItem({
    required this.leaveTypeId,
    required this.name,
    this.code = '',
  });

  final int leaveTypeId;
  final String name;
  final String code;

  factory LeaveTypeItem.fromJson(Map<String, dynamic> json) => LeaveTypeItem(
        leaveTypeId: _toInt(json['leaveTypeId'] ?? json['LeaveTypeId']),
        name: (json['name'] ?? json['Name'] ?? '').toString(),
        code: (json['code'] ?? json['Code'] ?? '').toString(),
      );
}

class LeaveBalanceItem {
  const LeaveBalanceItem({
    required this.leaveTypeId,
    required this.leaveTypeName,
    this.available = 0,
    this.used = 0,
  });

  final int leaveTypeId;
  final String leaveTypeName;
  final double available;
  final double used;

  factory LeaveBalanceItem.fromJson(Map<String, dynamic> json) =>
      LeaveBalanceItem(
        leaveTypeId: _toInt(json['leaveTypeId'] ?? json['LeaveTypeId']),
        leaveTypeName: (json['leaveTypeName'] ??
                json['LeaveTypeName'] ??
                json['typeName'] ??
                json['TypeName'] ??
                'Leave')
            .toString(),
        available: _toDouble(
          json['closingBalance'] ??
              json['ClosingBalance'] ??
              json['availableBalance'] ??
              json['AvailableBalance'] ??
              json['available'],
        ),
        used: _toDouble(json['used'] ?? json['Used'] ?? json['availed']),
      );
}

class LeaveApplicationItem {
  const LeaveApplicationItem({
    required this.applicationId,
    required this.leaveTypeName,
    required this.fromDate,
    required this.toDate,
    required this.days,
    required this.status,
    this.reason = '',
  });

  final int applicationId;
  final String leaveTypeName;
  final String fromDate;
  final String toDate;
  final double days;
  final String status;
  final String reason;

  bool get isPending => status.trim().toUpperCase() == 'PENDING';

  factory LeaveApplicationItem.fromJson(Map<String, dynamic> json) =>
      LeaveApplicationItem(
        applicationId: _toInt(
          json['applicationId'] ??
              json['ApplicationId'] ??
              json['id'] ??
              json['Id'],
        ),
        leaveTypeName: (json['leaveTypeName'] ??
                json['LeaveTypeName'] ??
                'Leave')
            .toString(),
        fromDate: (json['fromDate'] ?? json['FromDate'] ?? '').toString(),
        toDate: (json['toDate'] ?? json['ToDate'] ?? '').toString(),
        days: _toDouble(
          json['days'] ??
              json['Days'] ??
              json['totalDays'] ??
              json['TotalDays'],
        ),
        status: (json['status'] ?? json['Status'] ?? '').toString(),
        reason: (json['reason'] ?? json['Reason'] ?? '').toString(),
      );
}

class LeaveDaysPreview {
  const LeaveDaysPreview({
    this.totalDays = 0,
    this.deductibleDays = 0,
  });

  final double totalDays;
  final double deductibleDays;

  factory LeaveDaysPreview.fromJson(Map<String, dynamic> json) =>
      LeaveDaysPreview(
        totalDays: _toDouble(
          json['totalDays'] ??
              json['TotalDays'] ??
              json['calendarDays'] ??
              json['CalendarDays'],
        ),
        deductibleDays: _toDouble(
          json['deductibleDays'] ??
              json['DeductibleDays'] ??
              json['chargeableDays'] ??
              json['ChargeableDays'] ??
              json['days'],
        ),
      );
}

int _toInt(dynamic v) =>
    v is num ? v.toInt() : int.tryParse(v?.toString() ?? '') ?? 0;

double _toDouble(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? 0.0;
