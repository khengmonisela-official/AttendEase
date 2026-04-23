// lib/models/leave_balance.dart

class LeaveBalance {
  final String type;
  final double available;
  final double total;

  LeaveBalance({
    required this.type,
    required this.available,
    required this.total,
  });

  // Calculate used days for the UI
  double get used => total - available;

  // Convert to JSON for FastAPI later
  Map<String, dynamic> toJson() => {
    'type': type,
    'available': available,
    'total': total,
  };

  factory LeaveBalance.fromJson(Map<String, dynamic> json) {
    return LeaveBalance(
      type: json['type'] ?? '',
      available: (json['available'] ?? 0).toDouble(),
      total: (json['total'] ?? 0).toDouble(),
    );
  }
}