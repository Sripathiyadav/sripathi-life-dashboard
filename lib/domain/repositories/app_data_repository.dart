import '../models/app_data.dart';
import '../models/day_log.dart';

/// Where the app's data is kept. The screens never know which storage is
/// behind it, so moving to Firebase later means writing one new class.
abstract interface class AppDataRepository {
  /// Loads everything, with the habits ticked on [today].
  Future<AppData> load(String today);

  /// The modes and ticked habits of [days], for the weekly review.
  Future<List<DayLog>> loadDays(List<String> days);

  Future<void> save(AppData data);

  /// Deletes everything.
  Future<void> clear();
}
