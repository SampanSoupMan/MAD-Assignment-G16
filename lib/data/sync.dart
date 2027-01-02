import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../model/wellness_view_model.dart';
import 'api.dart';

/// Keeps water, meals and goals in step with the server.
/// Unsent entries are held in memory only, so closing the app loses them.
class Sync {
  Sync(this.vm, this.onError) {
    vm.onWaterAdded = (e) => _queue('POST', '/water', {
      'clientEntryId': _id(),
      'amountMl': e.ml,
      'loggedAt': DateTime.now().toIso8601String(),
    });
    vm.onMealAdded = (m) => _queue('POST', '/meals', {
      'clientEntryId': _id(),
      'mealName': m.name,
      'type': m.type,
      'caloriesKcal': m.calories,
      'notes': m.notes,
      if (m.demoPhoto.isNotEmpty) 'photoPath': m.demoPhoto,
      'loggedAt': DateTime.now().toIso8601String(),
    });
    vm.onGoalsChanged = () => _queue('PATCH', '/goals', {
      'waterGoal': vm.waterGoal,
      'calorieGoal': vm.calorieGoal,
      'stepGoal': vm.stepGoal,
    });
  }

  final WellnessViewModel vm;
  final void Function(String) onError;
  final List<(String, String, Map<String, Object?>)> _pending = [];
  bool _sending = false;

  String _id() => '${DateTime.now().microsecondsSinceEpoch}';
  void clear() => _pending.clear();

  Future<dynamic> _send(String method, String path, [Object? body]) async {
    final request = http.Request(method, Uri.parse('${Api.base}$path'))
      ..headers['Authorization'] = 'Bearer ${Api.token}'
      ..headers['Content-Type'] = 'application/json';
    if (body != null) request.body = jsonEncode(body);
    final response = await http.Response.fromStream(
      await request.send().timeout(const Duration(seconds: 10)),
    );
    if (response.statusCode >= 300) throw Exception(response.body);
    return jsonDecode(response.body);
  }

  Future<String> _upload(String path) async {
    final png = path.toLowerCase().endsWith('.png');
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${Api.base}/meal-photos'),
    )
      ..headers['Authorization'] = 'Bearer ${Api.token}'
      ..files.add(
        await http.MultipartFile.fromPath(
          'photo',
          path,
          contentType: MediaType('image', png ? 'png' : 'jpeg'),
        ),
      );
    final response = await http.Response.fromStream(
      await request.send().timeout(const Duration(seconds: 30)),
    );
    if (response.statusCode >= 300) throw Exception(response.body);
    return jsonDecode(response.body)['photoId'] as String;
  }

  void _queue(String method, String path, Map<String, Object?> body) {
    if (Api.token == null) return;
    _pending.add((method, path, body));
    flush();
  }

  Future<void> flush() async {
    if (_sending) return;
    _sending = true;
    try {
      while (_pending.isNotEmpty) {
        final (method, path, body) = _pending.first;
        final photo = body['photoPath'] as String?;
        if (photo != null) {
          body['photoId'] = await _upload(photo);
          body.remove('photoPath');
        }
        await _send(method, path, body);
        if (_pending.isNotEmpty) _pending.removeAt(0);
      }
    } catch (_) {
      onError('Not saved to the server yet. It will retry with your next entry.');
    } finally {
      _sending = false;
    }
  }

  String _time(String iso) {
    final t = DateTime.parse(iso);
    final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final minute = t.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${t.hour < 12 ? 'AM' : 'PM'}';
  }

  Future<void> load() async {
    final token = Api.token;
    if (token == null) return;
    final date = DateTime.now().toIso8601String().substring(0, 10);
    try {
      final me = await _send('GET', '/me');
      final water = await _send('GET', '/water?date=$date') as List;
      final meals = await _send('GET', '/meals?date=$date') as List;
      if (token != Api.token) return; // logged out meanwhile
      vm.loadToday(
        water: [
          for (final e in water.reversed)
            WaterEntry(e['amountMl'], _time(e['loggedAt'])),
        ],
        meals: [
          for (final m in meals)
            MealEntry(
              name: m['mealName'],
              type: m['type'],
              calories: m['caloriesKcal'],
              notes: m['notes'] ?? '',
              demoPhoto: m['photoId'] == null ? '' : 'saved',
              time: _time(m['loggedAt']),
            ),
        ],
        goals: [me['waterGoal'], me['calorieGoal'], me['stepGoal']],
      );
    } catch (_) {
      onError('Could not load your saved data.');
    }
  }
}
