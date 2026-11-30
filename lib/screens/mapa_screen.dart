import 'package:app_turismo/controllers/lugares_controller.dart';
import 'package:app_turismo/models/lugares_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

class MapaScreen extends StatefulWidget {
  const MapaScreen({super.key});

  @override
  State<MapaScreen> createState() => _MapaScreenState();
}

class _MapaScreenState extends State<MapaScreen> {
  static const LatLng _centroBarueri = LatLng(-23.5113, -46.8765);
  final MapController _mapController = MapController();
  LatLng? _localizacaoUsuario;
  bool _mapaPronto = false;
  bool _buscandoLocalizacao = false;
  String? _erroLocalizacao;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<LugaresController>().listarLugares();
    });
    _buscarLocalizacao(centralizar: true);
  }

  /// Busca a localização atual e, se pedido, centraliza o mapa.
  Future<void> _buscarLocalizacao({required bool centralizar}) async {
    if (_buscandoLocalizacao) return;
    setState(() {
      _buscandoLocalizacao = true;
      _erroLocalizacao = null;
    });

    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw Exception('Ative o serviço de localização do dispositivo.');
      }

      var permissao = await Geolocator.checkPermission();
      if (permissao == LocationPermission.denied) {
        permissao = await Geolocator.requestPermission();
      }
      if (permissao == LocationPermission.denied) {
        throw Exception('Permissão de localização não concedida.');
      }
      if (permissao == LocationPermission.deniedForever) {
        throw Exception(
          'Permissão bloqueada. Ative a localização nas configurações do app.',
        );
      }

      final posicao = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      if (!mounted) return;

      final ponto = LatLng(posicao.latitude, posicao.longitude);
      setState(() => _localizacaoUsuario = ponto);
      if (centralizar && _mapaPronto) {
        _mapController.move(ponto, 15);
      }
    } catch (erro) {
      if (mounted) setState(() => _erroLocalizacao = _mensagemErro(erro));
    } finally {
      if (mounted) setState(() => _buscandoLocalizacao = false);
    }
  }

  /// Converte falhas de localização em mensagens para a tela.
  String _mensagemErro(Object erro) {
    if (erro is PermissionDeniedException) {
      return 'Permissão de localização não concedida.';
    }
    if (erro is LocationServiceDisabledException) {
      return 'Ative o serviço de localização do dispositivo.';
    }
    return erro.toString().replaceFirst('Exception: ', '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mapa turístico')),
      body: Consumer<LugaresController>(
        builder: (context, lugaresController, _) {
          final lugares = lugaresController.lugares
              .where((lugar) => lugar.temCoordenadas)
              .toList();

          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: _centroBarueri,
                  initialZoom: 13,
                  onMapReady: () {
                    _mapaPronto = true;
                    final localizacao = _localizacaoUsuario;
                    if (localizacao != null) {
                      _mapController.move(localizacao, 15);
                    }
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.app_turismo',
                  ),
                  MarkerLayer(
                    markers: [
                      for (final lugar in lugares)
                        Marker(
                          point: LatLng(lugar.latitude, lugar.longitude),
                          width: 58,
                          height: 66,
                          child: _MarcadorLugar(
                            lugar: lugar,
                            onTap: () => _mostrarLugar(context, lugar),
                          ),
                        ),
                      if (_localizacaoUsuario case final localizacao?)
                        Marker(
                          point: localizacao,
                          width: 44,
                          height: 44,
                          child: const _MarcadorUsuario(),
                        ),
                    ],
                  ),
                  const RichAttributionWidget(
                    attributions: [
                      TextSourceAttribution('© OpenStreetMap contributors'),
                    ],
                  ),
                ],
              ),
              if (_erroLocalizacao != null)
                Positioned(
                  top: 12,
                  left: 12,
                  right: 72,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(_erroLocalizacao!),
                    ),
                  ),
                ),
              if (lugaresController.erro?.isNotEmpty ?? false)
                Positioned(
                  bottom: 16,
                  left: 12,
                  right: 72,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        'Não foi possível carregar os locais: ${lugaresController.erro}',
                      ),
                    ),
                  ),
                ),
              Positioned(
                right: 16,
                bottom: 24,
                child: FloatingActionButton(
                  heroTag: 'centralizar_localizacao',
                  tooltip: 'Mostrar minha localização',
                  onPressed: _buscandoLocalizacao
                      ? null
                      : () => _buscarLocalizacao(centralizar: true),
                  child: _buscandoLocalizacao
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location),
                ),
              ),
              if (lugaresController.carregando && lugares.isEmpty)
                const Positioned(
                  top: 16,
                  left: 0,
                  right: 0,
                  child: Center(child: CircularProgressIndicator()),
                ),
            ],
          );
        },
      ),
    );
  }

  /// Mostra detalhes e fotos do local em um painel inferior.
  void _mostrarLugar(BuildContext context, LugaresModel lugar) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(lugar.nome, style: Theme.of(context).textTheme.titleLarge),
              if (lugar.fotos.isNotEmpty) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: 190,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: lugar.fotos.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) => ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        lugar.fotos[index],
                        width: 260,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 260,
                          color: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerHighest,
                          child: const Icon(
                            Icons.broken_image_outlined,
                            size: 40,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              if (lugar.descricao.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(lugar.descricao),
              ],
              if (lugar.fotos.isEmpty) ...[
                const SizedBox(height: 8),
                const Text(
                  'Este estabelecimento ainda não tem foto cadastrada.',
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MarcadorLugar extends StatelessWidget {
  const _MarcadorLugar({required this.lugar, required this.onTap});

  final LugaresModel lugar;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: Theme.of(context).colorScheme.primary,
                width: 2,
              ),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 4),
              ],
            ),
            child: ClipOval(
              child: lugar.fotos.isEmpty
                  ? Icon(
                      Icons.store,
                      color: Theme.of(context).colorScheme.primary,
                    )
                  : Image.network(
                      lugar.fotos.first,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Icon(
                        Icons.store,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
            ),
          ),
          Icon(
            Icons.location_on,
            size: 17,
            color: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
    );
  }
}

class _MarcadorUsuario extends StatelessWidget {
  const _MarcadorUsuario();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.18),
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.blue.withValues(alpha: 0.45),
          width: 2,
        ),
      ),
      child: Center(
        child: Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: Colors.blue,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
          ),
        ),
      ),
    );
  }
}
