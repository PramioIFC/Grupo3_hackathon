import 'package:conecta_voz/main.dart';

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
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Image.asset('assets/Icon.png', fit: BoxFit.contain),
          ),
        ],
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
              if (_currentPosition != null)
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: _currentPosition!,
                      radius: 50,
                      color: lightBlue.withOpacity(0.2),
                      borderColor: lightBlue,
                      borderStrokeWidth: 2,
                      useRadiusInMeter: true,
                    ),
                  ],
                ),

              MarkerLayer(
                markers: List.generate(complaints.length, (index) {
                  return Marker(
                    point: LatLng(complaints[index].lat, complaints[index].lon),
                    width: 80,
                    height: 80,
                    child: GestureDetector(
                      onTap: () {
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
                                  padding: const EdgeInsets.all(16.0),
                                  child: StatefulBuilder(
                                    builder: (context, setLocalState) {
                                      return Column(
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              GestureDetector(
                                                onTap: () {
                                                  if (dev) {
                                                    setLocalState(() {
                                                      if (complaints[index]
                                                              .status <=
                                                          2) {
                                                        complaints[index]
                                                            .status += 1;
                                                      } else {
                                                        complaints[index]
                                                            .status = 1;
                                                      }
                                                    });
                                                  }

                                                  setState(() {});
                                                },
                                                child: Icon(
                                                  complaints[index].status == 1
                                                      ? Icons
                                                          .report_problem_rounded
                                                      : (complaints[index]
                                                                  .status ==
                                                              2
                                                          ? Icons.handyman
                                                          : Icons.stars),
                                                  color:
                                                      complaints[index]
                                                                  .status ==
                                                              1
                                                          ? Colors.red
                                                          : (complaints[index]
                                                                      .status ==
                                                                  2
                                                              ? Colors.orange
                                                              : Colors.green),
                                                  size: 30,
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Text(
                                                complaints[index].title,
                                                style: const TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 16),
                                          Text(complaints[index].description),
                                          const Spacer(),
                                          Text(
                                            'Likes: ${complaints[index].likes.toString()}',
                                          ),
                                          const SizedBox(height: 10),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: lightBlue,
                                              padding: const EdgeInsets.all(20),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(15),
                                              ),
                                            ),
                                            onPressed: () {
                                              setLocalState(() {
                                                complaints[index].likes += 1;
                                              });
                                              setState(
                                                () {},
                                              ); // atualiza também fora
                                            },
                                            child: const SizedBox(
                                              width: 260,
                                              height: 18,
                                              child: Center(
                                                child: Text(
                                                  "Apoiar",
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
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
                      child: Column(
                        children: [
                          Icon(
                            complaints[index].status == 1
                                ? Icons.report_problem_rounded
                                : (complaints[index].status == 2
                                    ? Icons.handyman
                                    : Icons.stars),
                            color:
                                complaints[index].status == 1
                                    ? Colors.red
                                    : (complaints[index].status == 2
                                        ? Colors.orange
                                        : Colors.green),
                            size:
                                complaints[index].likes
                                    .toDouble()
                                    .clamp(20, 40)
                                    .toDouble(),
                          ),
                          Container(
                            alignment: Alignment.center,
                            padding: EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: background,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              textAlign: TextAlign.center,
                              complaints[index].title,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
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
                      child: GestureDetector(
                        onTap: () {},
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
                  if (tappedPoint != null) {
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
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: BorderSide.none,
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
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
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: BorderSide.none,
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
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
                                      setState(() {
                                        if (_titleController.text.length > 20) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).clearSnackBars();
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                "O título é grande demais",
                                              ),
                                            ),
                                          );
                                        } else if (_titleController
                                                .text
                                                .isNotEmpty &&
                                            _descriptionController
                                                .text
                                                .isNotEmpty) {
                                          complaints.add(
                                            Complaint(
                                              title: _titleController.text,
                                              description:
                                                  _descriptionController.text,
                                              lat: tappedPoint!.latitude,
                                              lon: tappedPoint!.longitude,
                                              likes: 0,
                                              status: 1,
                                            ),
                                          );
                                          tappedPoint = null;
                                          _titleController.text = "";
                                          _descriptionController.text = "";
                                          Navigator.pop(context);
                                        } else {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).clearSnackBars();
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                "Preencha os dois campos para continuar",
                                              ),
                                            ),
                                          );
                                        }
                                      });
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
                  } else {
                    ScaffoldMessenger.of(context).clearSnackBars();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "Selecione um local próximo para relatar um problema",
                        ),
                      ),
                    );
                  }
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
    );
  }
}
