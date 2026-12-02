import 'package:basic_bible/src/features/sync/application/view_models/sync_choices_view_models.dart';
import 'package:basic_bible/src/features/sync/models/sync_choices.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<SyncChoicesController> controllerWith(
    Map<String, Object> values,
  ) async {
    SharedPreferences.setMockInitialValues(values);
    return SyncChoicesController(await SharedPreferences.getInstance());
  }

  test('everything syncs by default', () async {
    final choices = (await controllerWith({})).state;
    expect(choices.syncEverything, isTrue);
    expect(choices.enabled, SyncChoices.regularTypes);
  });

  test('turning "Sync everything" off keeps every type on', () async {
    final controller = await controllerWith({});
    await controller.setSyncEverything(false);
    expect(controller.state.enabled, SyncChoices.regularTypes);
  });

  test('individual choices only count with "Sync everything" off', () async {
    final controller = await controllerWith({});
    await controller.setTypeEnabled(SyncDataType.prayerList, false);
    expect(controller.state.isOn(SyncDataType.prayerList), isTrue);

    await controller.setSyncEverything(false);
    expect(controller.state.isOn(SyncDataType.prayerList), isFalse);
    expect(controller.state.isOn(SyncDataType.notes), isTrue);
  });

  test('choices survive a restart; unknown stored names are ignored', () async {
    final controller = await controllerWith({
      SyncChoicesController.syncEverythingKey: false,
      SyncChoicesController.selectedTypesKey: ['settings', 'fromTheFuture'],
    });
    expect(controller.state.enabled, {SyncDataType.settings});

    await controller.setTypeEnabled(SyncDataType.notes, true);
    final prefs = await SharedPreferences.getInstance();
    final reopened = SyncChoicesController(prefs).state;
    expect(reopened.enabled, {SyncDataType.settings, SyncDataType.notes});
  });

  test('imported hymn book files are opt-in and need hymn books', () async {
    final controller = await controllerWith({});
    expect(controller.state.isOn(SyncDataType.importedHymnBooks), isFalse);

    await controller.setTypeEnabled(SyncDataType.importedHymnBooks, true);
    expect(controller.state.isOn(SyncDataType.importedHymnBooks), isTrue);

    await controller.setSyncEverything(false);
    await controller.setTypeEnabled(SyncDataType.hymnBooks, false);
    expect(controller.state.isOn(SyncDataType.importedHymnBooks), isFalse);
  });

  test('turning types off after a delete keeps the rest on', () async {
    final controller = await controllerWith({});
    await controller.turnOff({SyncDataType.notes});

    expect(controller.state.syncEverything, isFalse);
    expect(controller.state.isOn(SyncDataType.notes), isFalse);
    expect(
      controller.state.enabled,
      SyncChoices.regularTypes.difference({SyncDataType.notes}),
    );
  });
}
