import 'dart:async';

import 'package:stretchy/equipment/equipment_store.dart';
import 'package:stretchy/routines/domain/equipment.dart';

class MemoryEquipmentStore implements EquipmentStore {
  MemoryEquipmentStore([Set<Equipment> owned = const {}]) : stored = {...owned};

  Set<Equipment> stored;
  int saves = 0;

  @override
  Future<Set<Equipment>> load() async => {...stored};

  @override
  Future<void> save(Set<Equipment> owned) async {
    saves++;
    stored = {...owned};
  }
}

class SlowFirstSaveEquipmentStore implements EquipmentStore {
  Set<Equipment> stored = {};
  final List<Set<Equipment>> written = [];
  final _firstSave = Completer<void>();

  void finishFirstSave() => _firstSave.complete();

  @override
  Future<Set<Equipment>> load() async => {...stored};

  @override
  Future<void> save(Set<Equipment> owned) async {
    final value = {...owned};
    final isFirst = written.isEmpty;
    written.add(value);
    if (isFirst) {
      await _firstSave.future;
    }
    stored = value;
  }
}

class BrokenEquipmentStore implements EquipmentStore {
  @override
  Future<Set<Equipment>> load() => Future.error(StateError('storage is unavailable'));

  @override
  Future<void> save(Set<Equipment> owned) => Future.error(StateError('storage is unavailable'));
}
