class HistoryItem {
  final String id;
  final String type;     // 'Attendance' or 'Leave'
  final String date;     // '2023-10-24'
  final String title;    // 'Checked In' or 'Sick Leave'
  final String subtitle; // '09:00 - 06:00' or 'Viral Fever (Full Day)'
  final String status;   // 'OnTime', 'Approved', 'Pending', etc.
  final int minutesWorked;

  HistoryItem({
    required this.id,
    required this.type,
    required this.date,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.minutesWorked,
    // this.minutesWorked = 0,
  });

    // --- API MAPPING ---Convert JSON List from FastAPI into Objects
  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      id: json['id']?.toString() ?? '', // FastAPI might send int or string
      type: json['type'] ?? 'Attendance',
      date: json['date'] ?? '',
      title: json['title'] ?? 'Unknown',
      subtitle: json['subtitle'] ?? '',
      status: json['status'] ?? 'Pending',
      minutesWorked: json['minutesWorked'] ?? 0, // Don't forget this!
    );
  }

  // Used for 'Check-In' or 'Request Leave' POST calls
  Map<String, dynamic> toJson() => {
    'type': type,
    'date': date,
    'title': title,
    'subtitle': subtitle,
    'status': status,
    'minutes_worked': minutesWorked,
  };

  // --- REUSABLE COPY METHOD ---
  // Essential for updating specific items in a list via Provider
  HistoryItem copyWith({
    String? id,
    String? type,
    String? date,
    String? title,
    String? subtitle,
    String? status,
    int? minutesWorked,
  }) {
    return HistoryItem(
      id: id ?? this.id,
      type: type ?? this.type,
      date: date ?? this.date,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      status: status ?? this.status,
      minutesWorked: minutesWorked ?? this.minutesWorked,
    );
  }

}
