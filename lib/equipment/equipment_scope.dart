import 'package:flutter/widgets.dart';

import 'equipment_settings.dart';

class EquipmentScope extends InheritedNotifier<EquipmentSettings> {
  const EquipmentScope({super.key, required EquipmentSettings settings, required super.child})
    : super(notifier: settings);

  static EquipmentSettings of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<EquipmentScope>();
    assert(scope != null, 'No EquipmentScope above this widget');
    return scope!.notifier!;
  }
}
