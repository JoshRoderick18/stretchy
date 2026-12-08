import '../routines/domain/equipment.dart';

abstract interface class EquipmentStore {
  Future<Set<Equipment>> load();

  Future<void> save(Set<Equipment> owned);
}
