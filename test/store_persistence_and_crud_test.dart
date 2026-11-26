import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poseidon/core/storage/local_cache_storage.dart';
import 'package:poseidon/data/mock/mock_user_profile_data.dart';
import 'package:poseidon/data/models/parking_location.dart';
import 'package:poseidon/data/stores/parking_store.dart';
import 'package:poseidon/ui/core/widgets/loading_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('LocalCacheStorage & Store Persistence', () {
    test('UserProfileStore persists full vehicle CRUD and favorites locally', () async {
      final cache = LocalCacheStorage();
      final store = UserProfileStore(cache: cache, initialLoggedIn: false);

      expect(store.vehicles.length, 2);

      // Create
      await store.addVehicle(
        name: 'Yamaha NMAX 155',
        plateNumber: 'd 2026 tlu',
        vehicleType: VehicleType.motor,
        colorLabel: 'Biru',
        setAsPrimary: true,
      );
      expect(store.vehicles.length, 3);
      final added = store.vehicles.last;
      expect(added.name, 'Yamaha NMAX 155');
      expect(added.plateNumber, 'D 2026 TLU');
      expect(added.isPrimary, isTrue);

      // Update
      await store.updateVehicle(
        id: added.id,
        name: 'Yamaha NMAX Turbo',
        plateNumber: 'D 9999 XYZ',
        vehicleType: VehicleType.mobil,
        colorLabel: 'Silver',
        setAsPrimary: true,
      );
      final updated = store.vehicles.firstWhere((v) => v.id == added.id);
      expect(updated.name, 'Yamaha NMAX Turbo');
      expect(updated.plateNumber, 'D 9999 XYZ');
      expect(updated.vehicleType, VehicleType.mobil);
      expect(updated.colorLabel, 'Silver');
      expect(updated.isPrimary, isTrue);

      // Toggle favorite (remove tult_motor)
      final favState = await store.toggleFavoriteParking('tult_motor');
      expect(favState, isFalse);
      expect(store.isFavoriteParking('tult_motor'), isFalse);

      // Delete
      await store.removeVehicle(added.id);
      expect(store.vehicles.any((v) => v.id == added.id), isFalse);
      expect(store.vehicles.any((v) => v.isPrimary), isTrue);

      // Verify state is restored cleanly in a new UserProfileStore instance
      final restoredStore = UserProfileStore(
        cache: cache,
        initialLoggedIn: false,
      );
      await restoredStore.initializeSession();
      expect(restoredStore.isFavoriteParking('tult_motor'), isFalse);
      expect(restoredStore.vehicles.length, 2);
    });

    test('ParkingStore.favoritesByVehicle treats favoriteIds as single source of truth', () {
      final parkingStore = ParkingStore();
      final motorFavorites = parkingStore.favoritesByVehicle(
        VehicleType.motor,
        const ['gku_motor'],
      );
      expect(motorFavorites.map((e) => e.id).toList(), ['gku_motor']);
    });
  });

  group('LoadingDialog.run', () {
    testWidgets('blocks interaction while running and dismisses on completion', (
      tester,
    ) async {
      final completer = Completer<String>();
      String? result;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await LoadingDialog.run(
                    context,
                    message: 'Menyimpan data...',
                    action: () => completer.future,
                  );
                },
                child: const Text('Run Action'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Run Action'));
      await tester.pump();

      expect(find.text('Menyimpan data...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete('done');
      await tester.pumpAndSettle();

      expect(find.text('Menyimpan data...'), findsNothing);
      expect(result, 'done');
    });
  });
}
