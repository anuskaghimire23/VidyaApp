
class LeaveRequestModel {

  final String subject;
  final String reason;
  final DateTime fromDate;
  final DateTime toDate;

  LeaveRequestModel({
    required this.subject,
    required this.reason,
    required this.fromDate,
    required this.toDate,
  });

}
