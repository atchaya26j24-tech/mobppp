import 'package:dropora/core/config/firebase_bootstrap.dart';
import 'package:dropora/core/localization/app_localizations.dart';
import 'package:dropora/data/models/analytics_report.dart';
import 'package:dropora/data/models/app_settings.dart';
import 'package:dropora/data/models/delivery_route.dart';
import 'package:dropora/data/models/delivery_tracking.dart';
import 'package:dropora/data/models/inventory_item.dart';
import 'package:dropora/data/models/relief_request.dart';
import 'package:dropora/data/models/route_sheet.dart';
import 'package:dropora/data/models/sync_record.dart';
import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/data/services/auth_service.dart';
import 'package:dropora/data/services/offline_sync_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppLocalizations', () {
    test('provides non-empty bilingual strings for en and ta', () async {
      const en = AppLocalizations(Locale('en'));
      const ta = AppLocalizations(Locale('ta'));

      expect(en.isTamil, isFalse);
      expect(ta.isTamil, isTrue);

      for (final l10n in [en, ta]) {
        expect(l10n.appName, isNotEmpty);
        expect(l10n.navHome, isNotEmpty);
        expect(l10n.navRelief, isNotEmpty);
        expect(l10n.navInventory, isNotEmpty);
        expect(l10n.navUiKit, isNotEmpty);
        expect(l10n.navProfile, isNotEmpty);
        expect(l10n.welcomeGreeting('Maya'), contains('Maya'));
        expect(l10n.workspaceProgress, isNotEmpty);
        expect(l10n.workspaceItems, isNotEmpty);
        expect(l10n.volunteerTeam, isNotEmpty);
        expect(l10n.deliveryTracking, isNotEmpty);
        expect(l10n.emergencyAndSafety, isNotEmpty);
        expect(l10n.reportsAndAnalytics, isNotEmpty);
        expect(l10n.offlineStorageSync, isNotEmpty);
        expect(l10n.languageAndAccessibility, isNotEmpty);
        expect(l10n.resetDefaults, isNotEmpty);
      }

      expect(en.navHome, isNot(equals(ta.navHome)));
      expect(ta.welcomeGreeting('Maya'), contains('வணக்கம்'));

      expect(AppLocalizations.delegate.isSupported(const Locale('en')), isTrue);
      expect(AppLocalizations.delegate.isSupported(const Locale('ta')), isTrue);
      expect(AppLocalizations.delegate.isSupported(const Locale('fr')), isFalse);

      final loaded = await AppLocalizations.delegate.load(const Locale('ta'));
      expect(loaded.isTamil, isTrue);
      expect(AppLocalizations.delegate.shouldReload(AppLocalizations.delegate),
          isFalse);
    });

    test('AppLocalizationsScope notifies only when languageCode changes', () {
      final enScope = AppLocalizationsScope(
        locale: const Locale('en'),
        child: const SizedBox.shrink(),
      );
      final enScope2 = AppLocalizationsScope(
        locale: const Locale('en', 'US'),
        child: const SizedBox.shrink(),
      );
      final taScope = AppLocalizationsScope(
        locale: const Locale('ta'),
        child: const SizedBox.shrink(),
      );

      expect(enScope2.updateShouldNotify(enScope), isFalse);
      expect(taScope.updateShouldNotify(enScope), isTrue);
    });
  });

  group('Core domain models', () {
    test('AppSettings serializes and clamps invalid JSON values', () {
      const defaults = AppSettings();
      expect(defaults.locale, const Locale('en'));

      final ta = defaults.copyWith(
        languageCode: 'ta',
        textScaleFactor: 1.3,
        highContrast: true,
        reducedMotion: true,
      );
      final restored = AppSettings.fromJson(ta.toJson());
      expect(restored.languageCode, 'ta');
      expect(restored.locale, const Locale('ta'));
      expect(restored.textScaleFactor, 1.3);
      expect(restored.highContrast, isTrue);
      expect(restored.reducedMotion, isTrue);

      final clamped = AppSettings.fromJson(const {
        'languageCode': 'xx',
        'textScaleFactor': 9.0,
      });
      expect(clamped.languageCode, 'en');
      expect(clamped.textScaleFactor, 1.5);
    });

    test('SyncQueueItem round-trips JSON and handles unknown enums safely', () {
      final item = SyncQueueItem(
        id: 's-1',
        entityType: 'ReliefRequest',
        entityId: 'r-1',
        operation: SyncOperationType.create,
        summary: 'Water supply',
        createdAt: DateTime(2026, 12, 28, 10, 5),
        status: SyncItemStatus.failed,
        retryCount: 2,
        lastError: 'Timeout',
      );
      final restored = SyncQueueItem.fromJson(item.toJson());
      expect(restored.id, 's-1');
      expect(restored.operation, SyncOperationType.create);
      expect(restored.status, SyncItemStatus.failed);
      expect(restored.retryCount, 2);
      expect(restored.lastError, 'Timeout');
      expect(restored.formattedCreatedAt, '2026-12-28 10:05');

      final cleared = restored.copyWith(
        status: SyncItemStatus.synced,
        clearError: true,
      );
      expect(cleared.lastError, isNull);

      final fallback = SyncQueueItem.fromJson(const {
        'id': 's-2',
        'operation': 'unknown_op',
        'status': 'unknown_status',
      });
      expect(fallback.operation, SyncOperationType.update);
      expect(fallback.status, SyncItemStatus.pending);
    });

    test('InventoryItem stockLevel classifies adequate, low, and out of stock',
        () {
      const base = InventoryItem(
        id: 'i-1',
        name: 'Water',
        category: ReliefCategory.water,
        quantity: 30,
        unit: 'crates',
        reorderThreshold: 15,
        location: 'Depot',
      );
      expect(base.stockLevel, StockLevel.adequate);
      expect(base.copyWith(quantity: 15).stockLevel, StockLevel.low);
      expect(base.copyWith(quantity: 0).stockLevel, StockLevel.outOfStock);
    });

    test('DeliveryShipment progress reflects tracking stage accurately', () {
      expect(TrackingStage.dispatched.progress, 0.25);
      expect(TrackingStage.inTransit.progress, 0.5);
      expect(TrackingStage.delayed.progress, 0.5);
      expect(TrackingStage.arrived.progress, 0.75);
      expect(TrackingStage.delivered.progress, 1.0);

      final shipment = DeliveryShipment(
        id: 'd-1',
        trackingCode: 'DRP-100',
        routeTitle: 'North Route',
        destination: 'Shelter A',
        recipientName: 'Priya',
        driverName: 'Ravi',
        vehicleCode: 'VAN-1',
        supplySummary: 'Water',
        currentStage: TrackingStage.delayed,
        estimatedArrival: DateTime(2026, 12, 28, 9, 5),
        events: const [],
      );
      expect(shipment.isDelayed, isTrue);
      expect(shipment.isDelivered, isFalse);
      expect(shipment.formattedEta, '09:05');
    });

    test('AnalyticsSummary and DeliveryRouteSheet neutralize CSV formulas', () {
      final summary = AnalyticsSummary(
        totalDeliveries: 1,
        completedCount: 1,
        delayedCount: 0,
        cancelledCount: 0,
        totalUnitsDelivered: 20,
        avgDurationMinutes: 30,
        onTimeRate: 1.0,
        categoryBreakdowns: const [],
      );
      final record = DeliveryHistoryRecord(
        id: 'h-1',
        trackingCode: 'DRP-1',
        destination: '=CMD("calc")',
        driverName: '+HYPERLINK("http://x")',
        category: ReliefCategory.water,
        unitsDelivered: 20,
        durationMinutes: 30,
        status: DeliveryHistoryStatus.completed,
        recordedAt: DateTime(2026, 12, 28, 8, 0),
      );
      final analyticsCsv = summary.toCsv([record]);
      expect(analyticsCsv, contains("\"'=CMD"));
      expect(analyticsCsv, contains("\"'+HYPERLINK"));

      final sheet = DeliveryRouteSheet(
        sheetId: 'RS-1',
        generatedAt: DateTime(2026, 12, 28, 9, 0),
        routeTitle: 'Relief',
        driverName: 'Ravi',
        vehicleCode: 'VAN-2',
        strategyLabel: 'Smart 2-Opt',
        totalStops: 1,
        deliveredCount: 0,
        remainingCount: 1,
        totalDistanceKm: 0,
        estimatedMinutes: 0,
        entries: const [
          RouteSheetEntry(
            stopNumber: 1,
            locationName: '@SUM(A1:A2)',
            address: '-10+20',
            coordinatesLabel: '13.0, 80.2',
            supplySummary: 'Water',
            statusLabel: 'Pending',
            priorityLabel: 'High',
            legDistanceKm: 0,
            cumulativeDistanceKm: 0,
          ),
        ],
      );
      final sheetCsv = sheet.toCsv();
      expect(sheetCsv, contains("'@SUM(A1:A2)"));
      expect(sheetCsv, contains("'-10+20"));
      expect(sheet.entries.first.legLabel, 'Origin');

      const stop = DeliveryStop(
        id: 'st-1',
        locationName: 'Depot',
        address: 'Main Rd',
        latitude: 13.0827,
        longitude: 80.2707,
        supplySummary: 'Food',
      );
      expect(stop.coordinatesLabel, '13.0827, 80.2707');
    });
  });

  group('Services & Bootstrap', () {
    test('LocalAuthService isolates accounts, updates profiles, and locks out',
        () async {
      final service = LocalAuthService();
      final user1 = await service.signUp(
        fullName: '  Alice  ',
        email: 'Alice@Example.com',
        password: 'StrongPassword1!',
        role: UserRole.member,
      );
      expect(user1.fullName, 'Alice');
      expect(user1.email, 'alice@example.com');

      await service.signOut();
      expect(service.currentUser, isNull);

      final user2 = await service.signUp(
        fullName: 'Bob',
        email: 'bob@example.com',
        password: 'StrongPassword1!',
        role: UserRole.admin,
      );
      expect(user2.role, UserRole.admin);

      final updated = await service.updateProfile(
        fullName: 'Bob Updated',
        bio: 'Field Lead',
        phone: '+91 9876543210',
      );
      expect(updated.fullName, 'Bob Updated');
      expect(updated.bio, 'Field Lead');

      await service.signOut();
      for (var i = 0; i < LocalAuthService.maxFailedAttempts; i++) {
        await expectLater(
          service.signIn(email: 'alice@example.com', password: 'wrong'),
          throwsA(isA<AuthException>()),
        );
      }

      await expectLater(
        service.signIn(
          email: 'alice@example.com',
          password: 'StrongPassword1!',
        ),
        throwsA(
          isA<AuthException>().having(
            (e) => e.message,
            'message',
            contains('Too many failed'),
          ),
        ),
      );

      // Reset password clears lockout
      await service.sendPasswordReset(email: 'alice@example.com');
      final signedIn = await service.signIn(
        email: 'alice@example.com',
        password: 'StrongPassword1!',
      );
      expect(signedIn.email, 'alice@example.com');
    });

    test('LocalOfflineSyncService recovers safely from corrupted cache JSON',
        () async {
      final store = InMemoryCacheStore();
      await store.writeString(LocalOfflineSyncService.queueKey, '{not valid');
      final service = LocalOfflineSyncService(store, seedSamples: false);
      expect(await service.loadQueue(), isEmpty);

      final seededService = LocalOfflineSyncService(store, seedSamples: true);
      expect(await seededService.loadQueue(), isNotEmpty);

      await seededService.clearCache();
      expect(await store.readString(LocalOfflineSyncService.queueKey), isNull);
    });

    test('bootstrapAuthService falls back safely to LocalAuthService',
        () async {
      final result = await bootstrapAuthService();
      expect(result.isFirebaseEnabled, isFalse);
      expect(result.service, isA<LocalAuthService>());
      expect(result.statusMessage, isNotEmpty);
    });
  });
}
