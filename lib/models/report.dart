class Report {
  final String? id;
  final String title;
  final String category;
  final String location;
  final String description;
  final DateTime date;
  final String status;

  Report({
    this.id,
    required this.title,
    required this.category,
    required this.location,
    required this.description,
    required this.date,
    required this.status,
  });

  factory Report.fromMap(Map<String, dynamic> m) => Report(
        id: m['id'] as String,
        title: m['title'] as String,
        category: m['category'] as String,
        location: m['location'] as String,
        description: m['description'] as String,
        date: DateTime.parse(m['report_date'] as String),
        status: m['status'] as String,
      );

  // user_id tidak dikirim: diisi otomatis oleh database (default auth.uid())
  Map<String, dynamic> toMap() => {
        'title': title,
        'category': category,
        'location': location,
        'description': description,
        'report_date': date.toIso8601String().substring(0, 10),
        'status': status,
      };
}
