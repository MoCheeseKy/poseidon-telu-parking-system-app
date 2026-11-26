import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poseidon/core/theme/app_transitions.dart';
import 'package:poseidon/data/mock/mock_parking_data.dart';
import 'package:poseidon/data/mock/mock_user_profile_data.dart';
import 'package:poseidon/data/models/parking_location.dart';
import 'package:poseidon/data/models/report_item.dart';
import 'package:poseidon/ui/core/widgets/app_bottom_nav_bar.dart';
import 'package:poseidon/ui/core/widgets/app_toast.dart';
import 'package:poseidon/ui/core/widgets/login_prompt_sheet.dart';
import 'package:poseidon/ui/core/widgets/parking_full_sheet.dart';
import 'package:poseidon/ui/core/widgets/permission_request_sheet.dart';
import 'package:poseidon/ui/core/widgets/poseidon_app_bar.dart';
import 'package:poseidon/ui/core/widgets/poseidon_sub_app_bar.dart';
import 'package:poseidon/ui/core/widgets/selected_parking_sheet.dart';
import 'package:poseidon/ui/core/widgets/shimmer_skeleton.dart';
import 'package:poseidon/ui/features/profile/views/registered_vehicles_screen.dart';
import 'package:poseidon/ui/features/report/widgets/report_card_item.dart';

void main() {
  group('AppToast Feedback Bottom Sheet', () {
    testWidgets('displays feedback bottom sheet and dismisses on button tap', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  AppToast.success(
                    context,
                    title: 'Laporan Terkirim',
                    message: 'Laporanmu sedang diteruskan ke petugas lapangan.',
                  );
                },
                child: const Text('Show Feedback'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Feedback'));
      await tester.pumpAndSettle();

      expect(find.text('Laporan Terkirim'), findsOneWidget);
      expect(
        find.text('Laporanmu sedang diteruskan ke petugas lapangan.'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('feedback_sheet_primary_button')));
      await tester.pumpAndSettle();
      expect(find.text('Laporan Terkirim'), findsNothing);
    });

    testWidgets(
      'auto-closes after 3 seconds for login/logout and runs redirect immediately if closed manually',
      (tester) async {
        int redirectCount = 0;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () async {
                    await AppToast.success(
                      context,
                      title: 'Berhasil Masuk',
                      message: 'Selamat datang kembali!',
                      autoCloseDuration: const Duration(seconds: 3),
                      primaryLabel: 'Lanjutkan Sekarang',
                    );
                    redirectCount++;
                  },
                  child: const Text('Trigger Login Feedback'),
                ),
              ),
            ),
          ),
        );

        // Case 1: Auto-close after 3 seconds
        await tester.tap(find.text('Trigger Login Feedback'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.text('Berhasil Masuk'), findsOneWidget);
        expect(redirectCount, 0);

        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        expect(find.text('Berhasil Masuk'), findsNothing);
        expect(redirectCount, 1);

        // Case 2: Manual close before 3 seconds redirects immediately
        await tester.tap(find.text('Trigger Login Feedback'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.text('Berhasil Masuk'), findsOneWidget);

        await tester.tap(find.byKey(const Key('feedback_sheet_close_button')));
        await tester.pumpAndSettle();
        expect(find.text('Berhasil Masuk'), findsNothing);
        expect(redirectCount, 2);
      },
    );
  });

  group('RegisteredVehiclesScreen edit form bottom sheet', () {
    testWidgets(
      'opens and closes vehicle edit bottom sheet without _dependents assertion error',
      (tester) async {
        final store = UserProfileStore();
        final firstVehicle = store.vehicles.first;

        await tester.pumpWidget(
          MaterialApp(
            home: RegisteredVehiclesScreen(store: store),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(ValueKey('edit_vehicle_${firstVehicle.id}')));
        await tester.pumpAndSettle();
        expect(find.text('Ubah Data Kendaraan'), findsOneWidget);

        await tester.tap(find.byKey(const Key('vehicle_form_close_button')));
        await tester.pumpAndSettle();
        expect(find.text('Ubah Data Kendaraan'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('ParkingFullSheet', () {
    testWidgets(
      'blocks routing to full parking and returns tapped available alternative',
      (tester) async {
        final fullLot = MockParkingData.allLocations.firstWhere(
          (l) => l.status == ParkingStatus.full,
        );
        ParkingLocation? selectedAlternative;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () async {
                    selectedAlternative = await ParkingFullSheet.show(
                      context,
                      fullLocation: fullLot,
                      allLocations: MockParkingData.allLocations,
                    );
                  },
                  child: const Text('Select Full Lot'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Select Full Lot'));
        await tester.pumpAndSettle();

        expect(find.text('Yah, ${fullLot.name} Penuh!'), findsOneWidget);
        expect(find.text('ALTERNATIF PARKIRAN TERDEKAT'), findsOneWidget);

        final firstAltFinder = find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key as ValueKey<String>).value.startsWith('full_alt_'),
        );
        expect(firstAltFinder, findsWidgets);

        await tester.tap(firstAltFinder.first);
        await tester.pumpAndSettle();

        expect(selectedAlternative, isNotNull);
        expect(selectedAlternative!.status, isNot(ParkingStatus.full));
        expect(selectedAlternative!.availableSlots, greaterThan(0));
      },
    );
  });

  group('LoginPromptSheet', () {
    testWidgets('returns true on proceed and false on cancel', (tester) async {
      bool? lastResult;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  lastResult = await LoginPromptSheet.show(
                    context,
                    title: 'Masuk Dulu Yuk!',
                    description: 'Login untuk membuat laporan.',
                  );
                },
                child: const Text('Open Prompt'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Prompt'));
      await tester.pumpAndSettle();

      expect(find.text('Masuk Dulu Yuk!'), findsOneWidget);
      expect(find.text('Masuk ke Akun SSO'), findsOneWidget);

      await tester.tap(find.byKey(const Key('login_prompt_proceed_button')));
      await tester.pumpAndSettle();
      expect(lastResult, isTrue);

      await tester.tap(find.text('Open Prompt'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('login_prompt_cancel_button')));
      await tester.pumpAndSettle();
      expect(lastResult, isFalse);
    });
  });

  group('PermissionRequestSheet', () {
    testWidgets('accepts, declines, and closes via floating X button', (
      tester,
    ) async {
      bool? lastResult;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  lastResult = await PermissionRequestSheet.show(
                    context,
                    kind: AppPermissionKind.location,
                  );
                },
                child: const Text('Ask Location'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Ask Location'));
      await tester.pumpAndSettle();
      expect(find.text('Boleh kami akses lokasimu?'), findsOneWidget);
      expect(find.text('Boleh, silakan'), findsOneWidget);
      expect(find.text('Nanti aja'), findsOneWidget);

      await tester.tap(find.byKey(const Key('permission_accept_button')));
      await tester.pumpAndSettle();
      expect(lastResult, isTrue);

      await tester.tap(find.text('Ask Location'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('permission_decline_button')));
      await tester.pumpAndSettle();
      expect(lastResult, isFalse);

      await tester.tap(find.text('Ask Location'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('permission_sheet_close_button')));
      await tester.pumpAndSettle();
      expect(lastResult, isFalse);
    });
  });

  group('SeamlessTabStack', () {
    testWidgets('keeps only active tab onstage so pages never overlap', (
      tester,
    ) async {
      int currentIndex = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              return Scaffold(
                body: SeamlessTabStack(
                  currentIndex: currentIndex,
                  backgroundColors: const [Colors.white, Colors.white],
                  children: const [
                    Center(child: Text('Tab Peta')),
                    Center(child: Text('Tab Laporan')),
                  ],
                ),
                bottomNavigationBar: ElevatedButton(
                  onPressed: () => setState(() => currentIndex = 1),
                  child: const Text('Switch Tab'),
                ),
              );
            },
          ),
        ),
      );

      expect(find.text('Tab Peta'), findsOneWidget);
      expect(find.text('Tab Laporan'), findsNothing);

      await tester.tap(find.text('Switch Tab'));
      await tester.pumpAndSettle();

      expect(find.text('Tab Peta'), findsNothing);
      expect(find.text('Tab Laporan'), findsOneWidget);
    });
  });

  group('Floating SelectedParkingSheet & Icon-Only AppBottomNavBar', () {
    testWidgets(
      'renders minimal floating route card (no X button, no detail section) and icon-only navbar',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Align(
                alignment: Alignment.bottomCenter,
                child: SelectedParkingSheet(
                  location: MockParkingData.tultParking,
                  distanceText: '1,2 km',
                  durationText: '4 mnt',
                  isRoadRoute: true,
                  onClose: () {},
                  onOpenDetail: () {},
                  onCancelDestination: () {},
                  onOpenGoogleMaps: () {},
                ),
              ),
              bottomNavigationBar: AppBottomNavBar(
                currentIndex: 0,
                onTabSelected: (_) {},
                onCenterAction: () {},
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text(MockParkingData.tultParking.name), findsOneWidget);
        expect(find.text('1,2 km'), findsOneWidget);
        expect(find.text('4 mnt'), findsOneWidget);
        expect(find.text('Google Maps'), findsOneWidget);
        expect(find.text('Batalkan'), findsOneWidget);
        expect(find.text('DETAIL AREA PARKIR'), findsNothing);
        expect(
          find.byKey(const Key('close_selected_parking_button')),
          findsNothing,
        );

        // Icon-only navbar (no visible text labels)
        expect(find.byKey(const Key('center_action_button')), findsOneWidget);
        expect(find.text('Peta'), findsNothing);
        expect(find.text('Laporan'), findsNothing);
      },
    );
  });

  group('Shimmer Skeletons', () {
    testWidgets('render cleanly without layout errors', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  ReportListSkeleton(itemCount: 2),
                  ActivityAnalyticsSkeleton(),
                  ParkingListSkeleton(itemCount: 2),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(ShimmerBox), findsWidgets);
    });
  });

  group('Minimal Notch-Safe Headers', () {
    testWidgets(
      'PoseidonAppBar renders notification button only and PoseidonSubAppBar renders back + notification only',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              appBar: PoseidonAppBar(currentTabIndex: 1),
              body: SizedBox.shrink(),
            ),
          ),
        );
        await tester.pump();
        expect(find.byKey(const Key('header_notification_button')), findsOneWidget);
        expect(find.text('Poseidon'), findsNothing);

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              appBar: PoseidonSubAppBar(title: 'Pengaturan Notifikasi'),
              body: SizedBox.shrink(),
            ),
          ),
        );
        await tester.pump();
        expect(find.byKey(const Key('sub_header_back_button')), findsOneWidget);
        expect(find.byKey(const Key('header_notification_button')), findsOneWidget);
        expect(find.text('Pengaturan Notifikasi'), findsNothing);
      },
    );
  });

  group('ReportCardItem', () {
    testWidgets('renders structured header, body, and single-line footer', (
      tester,
    ) async {
      const report = ReportItem(
        id: 'rep_1',
        reportNumber: '#R-12345-261126',
        title: 'Parkir Menghalangi Akses Keluar Parkiran',
        description: 'Satu unit sepeda motor diparkir melintang di jalur keluar.',
        status: ReportStatus.sedangDitinjau,
        timestamp: '26 November 2026, 13:25 WIB',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReportCardItem(report: report, onTap: () {}),
          ),
        ),
      );

      expect(find.text('Sedang Ditinjau'), findsOneWidget);
      expect(find.text('#R-12345-261126'), findsOneWidget);
      expect(find.text('26 November 2026, 13:25 WIB'), findsOneWidget);
      expect(find.text('Detail'), findsOneWidget);
    });
  });
}
