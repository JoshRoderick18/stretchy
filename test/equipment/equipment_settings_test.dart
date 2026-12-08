import 'package:flutter_test/flutter_test.dart';
import 'package:stretchy/equipment/equipment_settings.dart';
import 'package:stretchy/routines/domain/equipment.dart';

import '../support/memory_equipment_store.dart';

void main() {
  test('starts with the equipment the store holds', () async {
    final settings = await EquipmentSettings.load(MemoryEquipmentStore({Equipment.band}));

    expect(settings.owned, {Equipment.band});
    expect(settings.owns(Equipment.band), isTrue);
  });

  test('starts with no equipment when nothing was stored', () async {
    final settings = await EquipmentSettings.load(MemoryEquipmentStore());

    expect(settings.owned, isEmpty);
    expect(settings.owns(Equipment.band), isFalse);
  });

  test('toggling adds the equipment, tells its listeners and saves it', () async {
    final store = MemoryEquipmentStore();
    final settings = await EquipmentSettings.load(store);
    var notifications = 0;
    settings.addListener(() => notifications++);

    settings.toggle(Equipment.band);
    await pumpEventQueue();

    expect(settings.owned, {Equipment.band});
    expect(notifications, 1);
    expect(store.stored, {Equipment.band});
    expect(store.saves, 1);
  });

  test('toggling again removes the equipment and saves that', () async {
    final store = MemoryEquipmentStore({Equipment.band});
    final settings = await EquipmentSettings.load(store);

    settings.toggle(Equipment.band);
    await pumpEventQueue();

    expect(settings.owned, isEmpty);
    expect(store.stored, isEmpty);
  });

  test('two quick toggles leave the last choice stored even when the first save is slow', () async {
    final store = SlowFirstSaveEquipmentStore();
    final settings = await EquipmentSettings.load(store);

    settings.toggle(Equipment.band);
    settings.toggle(Equipment.band);
    await pumpEventQueue();
    store.finishFirstSave();
    await pumpEventQueue();

    expect(settings.owned, isEmpty);
    expect(store.stored, isEmpty);
  });

  test('starts with no equipment when the store cannot be read', () async {
    final settings = await EquipmentSettings.load(BrokenEquipmentStore());

    expect(settings.owned, isEmpty);
  });

  test('keeps the choice for this run when the store cannot be written', () async {
    final settings = await EquipmentSettings.load(BrokenEquipmentStore());

    settings.toggle(Equipment.band);
    await pumpEventQueue();

    expect(settings.owned, {Equipment.band});
  });
}
