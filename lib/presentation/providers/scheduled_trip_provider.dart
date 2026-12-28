import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:amazon_track_data/data/models/scheduled_trip.dart';
import 'auth_provider.dart';
import 'service_provider.dart';

/// Todas as viagens agendadas futuras (para passageiros).
/// Filtra apenas por data no Firestore para evitar índice composto.
/// O filtro de cancelamento é feito no cliente.
final upcomingTripsProvider =
    FutureProvider<List<ScheduledTrip>>((ref) async {
  final now = DateTime.now().millisecondsSinceEpoch;
  return ref.watch(firestoreDatasourceProvider).getUpcomingScheduledTrips(now);
});

/// Viagens agendadas do barqueiro atual.
/// Ordena no cliente para evitar índice composto (ownerId + departureDateMs).
final myScheduledTripsProvider =
    FutureProvider<List<ScheduledTrip>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return [];
  return ref
      .watch(firestoreDatasourceProvider)
      .getScheduledTripsByOwner(userId);
});

/// Comandos das viagens agendadas. Métodos em vez de FutureProvider.family:
/// o provider guardava o resultado por parâmetro, e repetir a chamada (por
/// exemplo, depois de uma falha sem internet) não executava de novo.
class ScheduledTripController {
  ScheduledTripController(this._ref);
  final Ref _ref;

  /// Cria a viagem com id novo e data de criação atual (ignora os de [trip]).
  Future<void> create(ScheduledTrip trip) async {
    final ds = _ref.read(firestoreDatasourceProvider);
    await ds.saveScheduledTrip(ScheduledTrip(
      id: ds.newScheduledTripId(),
      boatId: trip.boatId,
      boatName: trip.boatName,
      ownerId: trip.ownerId,
      ownerName: trip.ownerName,
      departurePoint: trip.departurePoint,
      arrivalPoint: trip.arrivalPoint,
      stops: trip.stops,
      departureDateMs: trip.departureDateMs,
      estimatedArrivalMs: trip.estimatedArrivalMs,
      availableSeats: trip.availableSeats,
      notes: trip.notes,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    ));
    _atualizarListas();
  }

  Future<void> cancel(String tripId) async {
    await _ref.read(firestoreDatasourceProvider).cancelScheduledTrip(tripId);
    _atualizarListas();
  }

  void _atualizarListas() {
    _ref.invalidate(myScheduledTripsProvider);
    _ref.invalidate(upcomingTripsProvider);
  }
}

final scheduledTripControllerProvider =
    Provider<ScheduledTripController>(ScheduledTripController.new);
