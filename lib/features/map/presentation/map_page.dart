import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../services/supabase_service.dart';
import '../../../services/geocoding_service.dart';
import '../data/location_repository.dart';
import '../models/saved_location.dart';
import '../../../widgets/app_snackbar.dart';
import '../widgets/my_location_button.dart';
import 'package:url_launcher/url_launcher.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final _mapController = MapController();
  LatLng? _myLatLng;
  bool _requestingLocation = false;
  Position? _lastPosition;
  late final LocationRepository _repo;
  bool _savingInProgress = false;
  String? _currentAddress;
  final List<_CustomPin> _customPins = [];
  LatLng? _currentCenter;

  @override
  void initState() {
    super.initState();
    _repo = LocationRepository(SupabaseService.client);
    _initLocation();
  }

  Future<void> _initLocation() async {
    setState(() => _requestingLocation = true);
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          showSnack(context, 'Permiso de ubicacion denegado permanentemente. Habilitalo en ajustes.', error: true);
        }
        return;
      }

      if (!(await Geolocator.isLocationServiceEnabled())) {
        if (mounted) showSnack(context, 'Activa el servicio de ubicacion (GPS).', error: true);
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
        timeLimit: const Duration(seconds: 12),
      );
      _lastPosition = pos;
      setState(() => _myLatLng = LatLng(pos.latitude, pos.longitude));
      _safeMoveTo(_myLatLng!);
      final addr = await GeocodingService.reverse(_myLatLng!);
      if (mounted) setState(() => _currentAddress = addr);
    } catch (_) {
      // ignore
    } finally {
      if (mounted) setState(() => _requestingLocation = false);
    }
  }

  void _safeMoveTo(LatLng latLng) {
    try {
      _mapController.move(latLng, 15);
    } catch (_) {}
  }

  Future<void> _logout() async {
    await SupabaseService.signOut();
    if (mounted) {
      showSnack(context, 'Sesion cerrada');
      context.go('/login');
    }
  }

  Future<void> _saveLocation({required LatLng at, double? accuracy, String source = 'gps', String? label}) async {
    try {
      if (_savingInProgress) return;
      _savingInProgress = true;
      await _repo.saveLocation(
        lat: at.latitude,
        lng: at.longitude,
        accuracy: accuracy,
        source: source,
        label: label,
      );
      if (!mounted) return;
      showSnack(context, 'Ubicacion guardada');
    } catch (e) {
      if (!mounted) return;
      showSnack(context, 'Error guardando: $e', error: true);
    } finally {
      _savingInProgress = false;
    }
  }

  Future<void> _promptSaveCurrent() async {
    final pos = _lastPosition;
    if (pos == null || _myLatLng == null) {
      showSnack(context, 'No hay ubicacion actual', error: true);
      return;
    }
    final label = await _askForLabel(initial: 'Punto actual');
    if (label == null) return;
    await _saveLocation(at: _myLatLng!, accuracy: pos.accuracy, source: 'gps', label: label);
  }

  Future<void> _promptSaveAt(LatLng latLng) async {
    final label = await _askForLabel(initial: 'Punto');
    if (label == null) return;
    await _saveLocation(at: latLng, accuracy: null, source: 'manual', label: label);
    setState(() => _customPins.add(_CustomPin(point: latLng, label: label)));
  }

  Future<String?> _askForLabel({String initial = ''}) async {
    final ctrl = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nombre del lugar'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'Etiqueta (opcional)',
            hintText: 'Ej. Casa, Trabajo, Cliente A',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.of(context).pop(ctrl.text.trim().isEmpty ? null : ctrl.text.trim()), child: const Text('Guardar')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>[];
    if (_myLatLng != null) {
      markers.add(
        Marker(
          width: 40,
          height: 40,
          point: _myLatLng!,
          child: const Icon(Icons.my_location, color: Colors.blue, size: 32),
        ),
      );
    }
    for (final pin in _customPins) {
      markers.add(
        Marker(
          width: 80,
          height: 80,
          point: pin.point,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.location_on, color: Colors.red, size: 32),
              if (pin.label != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6), boxShadow: const [BoxShadow(blurRadius: 2, color: Colors.black26)]),
                  child: Text(pin.label!, style: const TextStyle(fontSize: 11)),
                ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mapa'),
        actions: [
          IconButton(
            tooltip: 'Historial',
            onPressed: () {
              showModalBottomSheet(
                context: context,
                showDragHandle: true,
                builder: (_) => _HistoryListFuture(
                  repo: _repo,
                  onJump: (latLng) {
                    Navigator.of(context).pop();
                    _safeMoveTo(latLng);
                  },
                ),
              );
            },
            icon: const Icon(Icons.history),
          ),
          IconButton(
            tooltip: 'Cerrar sesion',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          )
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _myLatLng ?? const LatLng(40.4168, -3.7038),
              initialZoom: 12,
              onLongPress: (tapPos, latLng) => _promptSaveAt(latLng),
              onMapEvent: (event) {
                _currentCenter = event.camera.center;
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.maps_login',
              ),
              MarkerLayer(markers: markers),
              if (_lastPosition != null && _myLatLng != null)
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: _myLatLng!,
                      radius: (_lastPosition?.accuracy ?? 30).toDouble(),
                      color: Colors.blue.withOpacity(0.15),
                      borderColor: Colors.blue,
                      borderStrokeWidth: 1,
                    ),
                  ],
                ),
              const RichAttributionWidget(
                attributions: [
                  TextSourceAttribution('OpenStreetMap contributors'),
                ],
              ),
            ],
          ),
          // Crosshair at center to suggest "Guardar aquí"
          const IgnorePointer(
            child: Center(
              child: Icon(Icons.add_location_alt, size: 28, color: Colors.redAccent),
            ),
          ),
          if (_myLatLng != null)
            Positioned(
              left: 16,
              bottom: 90,
              child: Card(
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_myLatLng!.latitude.toStringAsFixed(6)}, ${_myLatLng!.longitude.toStringAsFixed(6)}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      if (_lastPosition?.accuracy != null)
                        Text('+/- ${_lastPosition!.accuracy.toStringAsFixed(1)} m'),
                      if (_currentAddress != null)
                        SizedBox(
                          width: 280,
                          child: Text(
                            _currentAddress!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          Positioned(
            left: 16,
            bottom: 16,
            child: MyLocationButton(
              loading: _requestingLocation,
              onPressed: () async {
                await _initLocation();
                final pos = _myLatLng;
                if (pos != null) _safeMoveTo(pos);
              },
            ),
          )
        ],
      ),
      // Bottom action row: Buscar, Guardar aquí (centro), Historial
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              FilledButton.tonalIcon(
                onPressed: _openSearch,
                icon: const Icon(Icons.search),
                label: const Text('Buscar'),
              ),
              FilledButton.icon(
                onPressed: () {
                  final c = _currentCenter ?? _myLatLng;
                  if (c != null) {
                    _promptSaveAt(c);
                  } else {
                    showSnack(context, 'Mueve el mapa para elegir un punto', error: true);
                  }
                },
                icon: const Icon(Icons.add_location_alt),
                label: const Text('Guardar aquí'),
              ),
              FilledButton.tonalIcon(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    showDragHandle: true,
                    builder: (_) => _HistoryListFuture(
                      repo: _repo,
                      onJump: (latLng) {
                        Navigator.of(context).pop();
                        _safeMoveTo(latLng);
                      },
                    ),
                  );
                },
                icon: const Icon(Icons.bookmarks_outlined),
                label: const Text('Mis lugares'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openSearch() async {
    final result = await showModalBottomSheet<GeocodeResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => const _SearchPlaceSheet(),
    );
    if (result != null) {
      final pos = LatLng(result.lat, result.lon);
      _safeMoveTo(pos);
      final label = await _askForLabel(initial: result.displayName);
      if (label != null) await _saveLocation(at: pos, source: 'search', label: label);
    }
  }
}

class _HistoryList extends StatelessWidget {
  const _HistoryList({required this.recent, required this.onJump, required this.onOpenExternal, required this.onDelete});
  final List<SavedLocation> recent;
  final void Function(LatLng) onJump;
  final void Function(SavedLocation) onOpenExternal;
  final Future<void> Function(SavedLocation) onDelete;

  @override
  Widget build(BuildContext context) {
    if (recent.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24.0),
        child: Text('Sin ubicaciones guardadas'),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: recent.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final it = recent[i];
        final title = it.label?.trim().isNotEmpty == true
            ? it.label!
            : '${it.lat.toStringAsFixed(6)}, ${it.lng.toStringAsFixed(6)}';
        return ListTile(
          title: Text(title),
          subtitle: Text('${it.lat.toStringAsFixed(6)}, ${it.lng.toStringAsFixed(6)} - ${it.createdAt.toLocal()} - +/- ${(it.accuracy ?? 0).toStringAsFixed(1)} m'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Abrir en mapas',
                icon: const Icon(Icons.directions_outlined),
                onPressed: () => onOpenExternal(it),
              ),
              IconButton(
                tooltip: 'Eliminar',
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  await onDelete(it);
                },
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
          onTap: () => onJump(LatLng(it.lat, it.lng)),
        );
      },
    );
  }
}

class _HistoryListFuture extends StatefulWidget {
  const _HistoryListFuture({required this.repo, required this.onJump});
  final LocationRepository repo;
  final void Function(LatLng) onJump;

  @override
  State<_HistoryListFuture> createState() => _HistoryListFutureState();
}

class _HistoryListFutureState extends State<_HistoryListFuture> {
  int _refresh = 0;

  Future<void> _delete(SavedLocation it) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar ubicación'),
        content: Text('¿Eliminar "${it.label ?? 'Ubicación'}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (ok == true) {
      await widget.repo.deleteLocation(it.id);
      if (mounted) setState(() => _refresh++);
    }
  }

  void _openExternal(SavedLocation it) async {
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=${it.lat},${it.lng}');
    // ignore: use_build_context_synchronously
    showSnack(context, 'Abriendo en Google Maps…');
    // url_launcher ya es dependencia del proyecto
    // ignore: deprecated_member_use
    // Launch en web/desktop puede abrir nueva pestaña/ventana
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<SavedLocation>>(
      key: ValueKey(_refresh),
      future: widget.repo.fetchRecent(limit: 20),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(24.0),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final data = snap.data ?? const [];
        return _HistoryList(
          recent: data,
          onJump: widget.onJump,
          onOpenExternal: _openExternal,
          onDelete: _delete,
        );
      },
    );
  }
}

class _SearchPlaceSheet extends StatefulWidget {
  const _SearchPlaceSheet();
  @override
  State<_SearchPlaceSheet> createState() => _SearchPlaceSheetState();
}

class _SearchPlaceSheetState extends State<_SearchPlaceSheet> {
  final _ctrl = TextEditingController();
  List<GeocodeResult> _results = const [];
  bool _loading = false;

  Future<void> _doSearch(String q) async {
    setState(() => _loading = true);
    final data = await GeocodingService.search(q);
    if (!mounted) return;
    setState(() {
      _results = data;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _ctrl,
              decoration: InputDecoration(
                labelText: 'Buscar lugar o dirección',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _ctrl.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _ctrl.clear();
                          setState(() => _results = const []);
                        },
                        icon: const Icon(Icons.clear),
                      ),
              ),
              onSubmitted: _doSearch,
            ),
          ),
          if (_loading) const LinearProgressIndicator(),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: _results.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final r = _results[i];
                return ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: Text(r.displayName, maxLines: 2, overflow: TextOverflow.ellipsis),
                  subtitle: Text('${r.lat.toStringAsFixed(6)}, ${r.lon.toStringAsFixed(6)}'),
                  onTap: () => Navigator.of(context).pop(r),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}

class _CustomPin {
  final LatLng point;
  final String? label;
  _CustomPin({required this.point, this.label});
}
