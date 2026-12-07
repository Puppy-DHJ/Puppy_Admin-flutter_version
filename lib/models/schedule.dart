/// 课程模型。服务器返回 snake_case 字段，数值字段为 int：
/// id, name, teacher, location, day_of_week, start_period, end_period,
/// start_week, end_week, start_time, end_time, created_at, updated_at
class Schedule {
  final String id;
  final String name;
  final String teacher;
  final String location;
  final String dayofweek;
  final String startperiod;
  final String endperiod;
  final String startweek;
  final String endweek;
  final String startTime;
  final String endTime;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Schedule({
    required this.id,
    required this.name,
    required this.teacher,
    required this.location,
    required this.dayofweek,
    required this.startperiod,
    required this.endperiod,
    required this.startweek,
    required this.endweek,
    required this.startTime,
    required this.endTime,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) {
    String s(dynamic v) => v?.toString() ?? '';
    DateTime? dt(dynamic v) =>
        v == null ? null : DateTime.tryParse(v.toString());
    final now = DateTime.now();
    return Schedule(
      id: s(json['id']),
      name: s(json['name']),
      teacher: s(json['teacher']),
      location: s(json['location']),
      dayofweek: s(json['day_of_week']),
      startperiod: s(json['start_period']),
      endperiod: s(json['end_period']),
      startweek: s(json['start_week']),
      endweek: s(json['end_week']),
      startTime: s(json['start_time']),
      endTime: s(json['end_time']),
      createdAt: dt(json['created_at']) ?? now,
      updatedAt: dt(json['updated_at']) ?? now,
    );
  }
}
