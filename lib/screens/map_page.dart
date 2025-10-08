import 'package:conecta_voz/dao/complaints_dao.dart';
import 'package:conecta_voz/main.dart';
import 'package:conecta_voz/model/complaint_model.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_popup_card/flutter_popup_card.dart';

void main() {
  runApp(const MapPage());
}

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController _mapController = MapController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  LatLng? _currentPosition;
  StreamSubscription<Position>? _positionStream;
  LatLng? tappedPoint;

  // Adicione esta variável para controlar o future do banco de dados
  Future<List<Map<dynamic, dynamic>>>? _complaintsFuture;

  // Novo método para carregar as reclamações
  void _loadComplaints() {
    setState(() {
      _complaintsFuture = findAll();
    });
  }

  Future<void> _getCurrentLocationAndMoveMap() async {
    try {
      Position position = await _determinePosition();
      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
      });
      _mapController.move(LatLng(position.latitude, position.longitude), 16.5);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao obter localização: ${e.toString()}')),
        );
      }
    }
  }

  void _startLocationTracking() {
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );
    _positionStream = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen((Position position) {
      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
      });
    });
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Os serviços de localização estão desativados.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('As permissões de localização foram negadas.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
        'As permissões de localização foram negadas permanentemente.',
      );
    }

    return await Geolocator.getCurrentPosition();
  }

  @override
  void initState() {
    super.initState();

    _getCurrentLocationAndMoveMap();
    _startLocationTracking();
    _loadComplaints(); // Carrega as reclamações ao iniciar
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: background,
        toolbarHeight: 80,
        leadingWidth: 80,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset('assets/Icon.png', fit: BoxFit.contain),
        ),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,

            options: MapOptions(
              initialCenter: LatLng(-27.509364, 52.128928),
              initialZoom: 9.2,

              onTap: (tapPosition, point) {
                setState(() {
                  tappedPoint = point;
                });
              },
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.conecta_voz',
              ),

              /*FutureBuilder<List<Map<dynamic, dynamic>>>(
                initialData: const [],
                future: findAll(),
                builder: (context, snapshot) {
                  switch (snapshot.connectionState) {
                    case ConnectionState.waiting:
                    case ConnectionState.active:
                      return Center(child: CircularProgressIndicator());
                    case ConnectionState.none:
                      debugPrint("Conexão não estabelecida");
                    case ConnectionState.done:
                      List<Map<String, dynamic>> complaints =
                          (snapshot.data as List<Map<dynamic, dynamic>>)
                                      .toString()
                                      .trim() ==
                                  "[]".trim()
                              ? [{}]
                              : snapshot.data as List<Map<String, dynamic>>;

                      return ListView.builder(
                        itemCount: complaints.length,
                        itemBuilder: (context, index) {
                          if (snapshot.data.toString().trim() == "[]".trim()) {
                            return Text("");
                          }
                          return MarkerLayer(
                            markers: [
                              Marker(
                                child: Text("A"),
                                point: LatLng(-27.509364, 52.128928),
                              ),
                            ],
                          );
                        },
                      );
                  }
                  return Text("Erro desconhecido");
                },
              ),*/
              MarkerLayer(
                markers: [
                  Marker(
                    point: LatLng(-27.2019498, -52.085467000000025),
                    child: Icon(
                      Icons.stars_rounded,
                      size: 30,
                      color: Colors.amber,
                    ),
                  ),
                ],
              ),
              if (_currentPosition != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _currentPosition!,
                      child: Icon(
                        Icons.location_on,
                        size: 40,
                        color: lightBlue,
                      ),
                    ),
                  ],
                ),

              if (tappedPoint != null &&
                  _currentPosition != null &&
                  Distance().distance(tappedPoint!, _currentPosition!) < 50)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: tappedPoint!,
                      width: 248,
                      height: 50,
                      child: Column(
                        children: [
                          Text("Relatar Problema"),
                          Icon(
                            Icons.add_location_rounded,
                            size: 22,
                            color: darkBlue,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
          Align(
            alignment: Alignment.bottomLeft,

            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: FloatingActionButton(
                heroTag: 'leftButton',
                shape: CircleBorder(),

                backgroundColor: lightGray,
                onPressed: () {
                  showPopupCard(
                    context: context,
                    builder: (context) {
                      return PopupCard(
                        elevation: 8,
                        color: background,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: SizedBox(
                          height: 460,
                          width: 300,
                          child: Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                Text('Relatar Problema'),
                                SizedBox(height: 16),
                                SizedBox(
                                  width: 300,
                                  child: TextField(
                                    controller: _titleController,
                                    decoration: InputDecoration(
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide.none,
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide.none,
                                      ),
                                      filled: true,
                                      fillColor: lightGray,
                                      border: InputBorder.none,
                                      labelStyle: TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      floatingLabelStyle: TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.w400,
                                        fontSize: 16,
                                      ),
                                      label: Text("Melhoria Sugerida"),
                                      focusColor: darkBlue,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 24),
                                SizedBox(
                                  width: 300,
                                  child: TextField(
                                    controller: _descriptionController,
                                    maxLength: 200,
                                    maxLines: 6,
                                    minLines: 1,
                                    decoration: InputDecoration(
                                      focusColor: darkBlue,

                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide.none,
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide.none,
                                      ),
                                      filled: true,

                                      fillColor: lightGray,
                                      border: InputBorder.none,
                                      labelStyle: TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      floatingLabelStyle: TextStyle(
                                        color: Colors.black,

                                        fontWeight: FontWeight.w400,
                                        fontSize: 16,
                                      ),

                                      label: Text("Descrição"),
                                    ),
                                  ),
                                ),
                                Spacer(),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: lightBlue,
                                    padding: const EdgeInsets.all(20),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                  ),
                                  onPressed: () async {
                                    final newComplaint = Complaint(
                                      title: _titleController.text,
                                      description: _descriptionController.text,
                                      position: tappedPoint.toString(),
                                    );

                                    await insertComplaint(newComplaint);
                                    _loadComplaints(); // Recarrega os dados do mapa
                                    Navigator.pop(context);
                                  },
                                  child: SizedBox(
                                    width: 260,
                                    height: 18,
                                    child: Center(
                                      child: Text(
                                        "Enviar",
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                    alignment: Alignment.center,
                    useSafeArea: true,
                    dimBackground: true,
                  );
                },
                tooltip: 'Relatar Problema em Sua Posição',
                child: Icon(Icons.message, color: darkBlue, size: 32),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'rightButton',
        backgroundColor: lightGray,
        onPressed: _getCurrentLocationAndMoveMap,
        tooltip: 'Localização Atual',
        child: Icon(Icons.my_location, color: darkBlue, size: 32),
      ),
      bottomNavigationBar: FutureBuilder<List<Map<dynamic, dynamic>>>(
        initialData: const [],
        future: findAll(),
        builder: (context, snapshot) {
          switch (snapshot.connectionState) {
            case ConnectionState.waiting:
            case ConnectionState.active:
              return Center(child: CircularProgressIndicator());
            case ConnectionState.none:
              debugPrint("Conexão não estabelecida");
            case ConnectionState.done:
              List<Map<String, dynamic>> complaints =
                  (snapshot.data as List<Map<dynamic, dynamic>>)
                              .toString()
                              .trim() ==
                          "[]".trim()
                      ? [{}]
                      : snapshot.data as List<Map<String, dynamic>>;

              return ListView.builder(
                itemCount: complaints.length,
                itemBuilder: (context, index) {
                  if (snapshot.data.toString().trim() == "[]".trim()) {
                    return Text("");
                  }
                  return Text(complaints[index]['position']?.toString() ?? "");
                },
              );
          }
          return Text("Erro desconhecido");
        },
      ),
    );
  }
}
