import 'package:flutter/foundation.dart';

import '../routines/domain/equipment.dart';
import 'equipment_store.dart';

class EquipmentSettings extends ChangeNotifier {
  EquipmentSettings(this._store, Set<Equipment> owned) : _owned = {...owned};

  static Future<EquipmentSettings> load(EquipmentStore store) async {
    try {
      return EquipmentSettings(store, await store.load());
    } catch (error) {
      debugPrint('Owned equipment could not be read: $error');
      return EquipmentSettings(store, const {});
    }
  }

  final EquipmentStore _store;
  final Set<Equipment> _owned;
  Future<void> _lastSave = Future.value();

  Set<Equipment> get owned => Set.unmodifiable(_owned);

  bool owns(Equipment equipment) => _owned.contains(equipment);

  void toggle(Equipment equipment) {
    if (!_owned.remove(equipment)) {
      _owned.add(equipment);
    }
    notifyListeners();
    _lastSave = _lastSave.then((_) => _save());
  }

  Future<void> _save() async {
    try {
      await _store.save(owned);
    } catch (error) {
      debugPrint('Owned equipment could not be saved: $error');
    }
  }
}
