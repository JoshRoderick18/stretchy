import 'package:shared_preferences/shared_preferences.dart';

import '../routines/domain/equipment.dart';
import 'equipment_store.dart';

class PreferencesEquipmentStore implements EquipmentStore {
  static const key = 'owned_equipment';

  late final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  @override
  Future<Set<Equipment>> load() async {
    final names = await _preferences.getStringList(key) ?? const <String>[];
    return {
      for (final equipment in Equipment.values)
        if (names.contains(equipment.name)) equipment,
    };
  }

  @override
  Future<void> save(Set<Equipment> owned) {
    return _preferences.setStringList(key, [for (final equipment in owned) equipment.name]);
  }
}
