import 'package:dropora/data/models/delivery_tracking.dart';
import 'package:dropora/data/repositories/delivery_tracking_repository.dart';
import 'package:flutter/foundation.dart';

class DeliveryTrackingViewModel extends ChangeNotifier {
  DeliveryTrackingViewModel(this._repository);

  final DeliveryTrackingRepository _repository;

  List<DeliveryShipment> _shipments = <DeliveryShipment>[];
  bool _isLoading = false;
  TrackingStage? _stageFilter;
  String _searchQuery = '';
  int _nextId = 1;

  List<DeliveryShipment> get shipments =>
      List<DeliveryShipment>.unmodifiable(_shipments);
  bool get isLoading => _isLoading;
  TrackingStage? get stageFilter => _stageFilter;
  String get searchQuery => _searchQuery;

  int get totalCount => _shipments.length;
  int get deliveredCount => _shipments.where((s) => s.isDelivered).length;
  int get delayedCount => _shipments.where((s) => s.isDelayed).length;
  int get activeCount =>
      _shipments.where((s) => !s.isDelivered).length;

  List<DeliveryShipment> get filteredShipments {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = _shipments.where((shipment) {
      if (_stageFilter != null && shipment.currentStage != _stageFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      return shipment.trackingCode.toLowerCase().contains(query) ||
          shipment.destination.toLowerCase().contains(query) ||
          shipment.driverName.toLowerCase().contains(query) ||
          shipment.recipientName.toLowerCase().contains(query) ||
          shipment.supplySummary.toLowerCase().contains(query);
    });
    return List<DeliveryShipment>.unmodifiable(filtered);
  }

  Future<void> loadShipments() async {
    _isLoading = true;
    notifyListeners();
    try {
      _shipments = List<DeliveryShipment>.of(await _repository.getShipments());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createShipment({
    required String destination,
    required String recipientName,
    required String driverName,
    required String vehicleCode,
    required String supplySummary,
    String routeTitle = 'Ad-hoc Relief Dispatch',
  }) async {
    final trimmedDest = destination.trim();
    final trimmedDriver = driverName.trim();
    if (trimmedDest.isEmpty || trimmedDriver.isEmpty) return false;

    final now = DateTime.now();
    final seq = _nextId++;
    final code = 'DRP-${2043 + seq}';
    final shipment = DeliveryShipment(
      id: 'trk-${now.microsecondsSinceEpoch}-$seq',
      trackingCode: code,
      routeTitle: routeTitle.trim().isEmpty
          ? 'Ad-hoc Relief Dispatch'
          : routeTitle.trim(),
      destination: trimmedDest,
      recipientName: recipientName.trim().isEmpty
          ? 'Site Coordinator'
          : recipientName.trim(),
      driverName: trimmedDriver,
      vehicleCode:
          vehicleCode.trim().isEmpty ? 'TN-01-REL-NEW' : vehicleCode.trim(),
      supplySummary: supplySummary.trim().isEmpty
          ? 'Relief supply parcel'
          : supplySummary.trim(),
      currentStage: TrackingStage.dispatched,
      estimatedArrival: now.add(const Duration(minutes: 45)),
      events: [
        DeliveryEvent(
          id: 'ev-${now.microsecondsSinceEpoch}-$seq',
          stage: TrackingStage.dispatched,
          note: 'Dispatch created and assigned to $trimmedDriver.',
          timestamp: now,
          actorName: 'Dispatch Desk',
        ),
      ],
    );

    _shipments = <DeliveryShipment>[shipment, ..._shipments];
    await _repository.saveAll(_shipments);
    notifyListeners();
    return true;
  }

  Future<void> updateStage(
    String id,
    TrackingStage nextStage, {
    String? note,
    String actorName = 'Operations Team',
  }) async {
    final now = DateTime.now();
    final resolvedNote = (note != null && note.trim().isNotEmpty)
        ? note.trim()
        : 'Status updated to ${nextStage.label}.';

    _shipments = _shipments.map((shipment) {
      if (shipment.id != id) return shipment;
      final event = DeliveryEvent(
        id: 'ev-${now.microsecondsSinceEpoch}-${_nextId++}',
        stage: nextStage,
        note: resolvedNote,
        timestamp: now,
        actorName: actorName,
      );
      return shipment.copyWith(
        currentStage: nextStage,
        events: <DeliveryEvent>[...shipment.events, event],
      );
    }).toList();

    await _repository.saveAll(_shipments);
    notifyListeners();
  }

  Future<void> deleteShipment(String id) async {
    _shipments = _shipments.where((shipment) => shipment.id != id).toList();
    await _repository.saveAll(_shipments);
    notifyListeners();
  }

  void setStageFilter(TrackingStage? stage) {
    if (_stageFilter == stage) return;
    _stageFilter = stage;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    if (_stageFilter == null && _searchQuery.isEmpty) return;
    _stageFilter = null;
    _searchQuery = '';
    notifyListeners();
  }
}
