import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:amazon_track_data/data/models/route_model.dart';
import 'package:amazon_track_data/data/models/stop_model.dart';
import 'auth_provider.dart';
import 'service_provider.dart';

final allRoutesProvider = FutureProvider<List<RouteModel>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final routeRepo = ref.watch(routeRepositoryProvider);
  final routes = await routeRepo.getAllRoutes();
  return routes
      .where((route) => route.ownerId.isEmpty || route.ownerId == userId)
      .toList();
});

// Alias para compatibilidade
final routesProvider = allRoutesProvider;

final allStopsProvider = FutureProvider<List<StopModel>>((ref) async {
  final routeRepo = ref.watch(routeRepositoryProvider);
  return await routeRepo.getAllStops();
});

/// Comandos das rotas. Método em vez de FutureProvider.family: o provider
/// guardava o resultado por parâmetro, e repetir a mesma rota (por exemplo,
/// depois de uma falha sem internet) não gravava de novo.
class RouteController {
  RouteController(this._ref);
  final Ref _ref;

  Future<void> create(RouteModel route) async {
    await _ref.read(routeRepositoryProvider).createRoute(route);
    _ref.invalidate(allRoutesProvider);
  }
}

final routeControllerProvider =
    Provider<RouteController>(RouteController.new);

final selectedRouteProvider = StateProvider<RouteModel?>((ref) => null);

final customRouteProvider = StateProvider<RouteModel?>((ref) => null);
