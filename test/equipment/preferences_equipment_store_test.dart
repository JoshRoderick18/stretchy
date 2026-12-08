import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:stretchy/equipment/equipment_settings.dart';
import 'package:stretchy/equipment/preferences_equipment_store.dart';
import 'package:stretchy/routines/domain/equipment.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
  });

  test('reads no equipment before anything was saved', () async {
    expect(await PreferencesEquipmentStore().load(), isEmpty);
  });

  test('saves the owned equipment and a new store reads it back', () async {
    await PreferencesEquipmentStore().save({Equipment.band});

    expect(await PreferencesEquipmentStore().load(), {Equipment.band});
  });

  test('saving an empty set clears what was stored', () async {
    await PreferencesEquipmentStore().save({Equipment.band});
    await PreferencesEquipmentStore().save({});

    expect(await PreferencesEquipmentStore().load(), isEmpty);
  });

  test('the settings start with no equipment when the device offers no storage', () async {
    SharedPreferencesAsyncPlatform.instance = null;

    final settings = await EquipmentSettings.load(PreferencesEquipmentStore());
    settings.toggle(Equipment.band);
    await pumpEventQueue();

    expect(settings.owned, {Equipment.band});
  });

  test('ignores stored names it does not know', () async {
    await SharedPreferencesAsync().setStringList(PreferencesEquipmentStore.key, ['rope', 'band']);

    expect(await PreferencesEquipmentStore().load(), {Equipment.band});
  });
}
