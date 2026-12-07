import 'package:puppy_blog/models/schedule.dart';
import 'package:puppy_blog/services/api_client.dart';

Future<List<Schedule>> getSchedule() async {
  final res = await dio.post('/api/timetable/get', data: {});
  final courses = res.data['courses'] as List? ?? [];
  final list = courses
      .map((e) => Schedule.fromJson(e as Map<String, dynamic>))
      .toList();
  list.sort((a, b) {
    final da = int.tryParse(a.dayofweek) ?? 0;
    final db = int.tryParse(b.dayofweek) ?? 0;
    if (da != db) return da - db;
    return a.startTime.compareTo(b.startTime);
  });
  return list;
}
