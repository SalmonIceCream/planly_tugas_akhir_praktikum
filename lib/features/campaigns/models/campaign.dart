import '../../../shared/models/enums.dart';

class Campaign {
  const Campaign({
    required this.id,
    required this.title,
    required this.startDate,
    required this.endDate,
    this.objective = '',
    this.targetAudience = '',
    this.budget = 0,
    this.budgetSpent = 0,
    this.status = CampaignStatus.planning,
    this.locationName,
    this.latitude,
    this.longitude,
  });

  final String id; // '' untuk campaign baru yang belum disimpan
  final String title;
  final String objective;
  final String targetAudience;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;
  final double budgetSpent; // pengeluaran aktual
  final CampaignStatus status;
  final String? locationName;
  final double? latitude;
  final double? longitude;

  bool get hasLocation => latitude != null && longitude != null;

  double get budgetRemaining => budget - budgetSpent;
  int get durationDays => endDate.difference(startDate).inDays + 1;

  factory Campaign.fromMap(Map<String, dynamic> m) => Campaign(
    id: m['id'] as String,
    title: m['title'] as String,
    objective: (m['objective'] as String?) ?? '',
    targetAudience: (m['target_audience'] as String?) ?? '',
    startDate: DateTime.parse(m['start_date'] as String),
    endDate: DateTime.parse(m['end_date'] as String),
    budget: (m['budget'] as num?)?.toDouble() ?? 0,
    budgetSpent: (m['budget_spent'] as num?)?.toDouble() ?? 0,
    status: CampaignStatus.fromValue(m['status'] as String?),
    locationName: m['location_name'] as String?,
    latitude: (m['latitude'] as num?)?.toDouble(),
    longitude: (m['longitude'] as num?)?.toDouble(),
  );

  /// Untuk insert/update. owner_id diisi otomatis oleh database (auth.uid()),
  /// budget_spent tidak ikut dikirim agar tidak tertimpa.
  Map<String, dynamic> toMap() => {
    'title': title,
    'objective': objective,
    'target_audience': targetAudience,
    'start_date': _date(startDate),
    'end_date': _date(endDate),
    'budget': budget,
    'status': status.value,
    'location_name': locationName,
    'latitude': latitude,
    'longitude': longitude,
  };

  static String _date(DateTime d) => d.toIso8601String().substring(0, 10);
}