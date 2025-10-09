import 'package:conecta_voz/dao/complaints_dao.dart';
import 'package:conecta_voz/main.dart';
import 'package:conecta_voz/model/complaint_model.dart';

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_popup_card/flutter_popup_card.dart';

// Importando o pacote de seleção de arquivos
import 'package:file_picker/file_picker.dart';

import 'package:permission_handler/permission_handler.dart';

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

  double _currentZoom = 9.2;

  List<Complaint> _complaints = [];

  PlatformFile? _selectedFile;

  Future<void> _selecionarArquivo() async {
    await [Permission.storage].request();

    FilePickerResult? resultado = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.image,
      withData: true,
    );

    if (resultado != null && resultado.files.isNotEmpty) {
      setState(() {
        _selectedFile = resultado.files.first;
      });
    } else {
      setState(() {
        _selectedFile = null;
      });
    }
  }

  Future<void> _loadComplaints() async {
    final List<Map<dynamic, dynamic>> rawData = await findAll();

    final List<Map<String, dynamic>> complaintsMap =
        rawData.map((map) {
          return Map<String, dynamic>.from(map);
        }).toList();

    final List<Complaint> complaintsList =
        complaintsMap.map((map) {
          return Complaint.fromMap(map);
        }).toList();

    if (mounted) {
      setState(() {
        _complaints = complaintsList;
      });
    }
  }

  //Inserir sala no bd local de partidas
  Future<void> _insertNewComplaint(complaint) async {
    await insertComplaint(complaint);
    _loadComplaints();
  }

  Future<void> _updateComplaintStatus(Complaint complaint) async {
    if (complaint.status < 3) {
      complaint.status += 1;
    } else {
      complaint.status = 1;
    }

    await updateComplaint(complaint);

    await _loadComplaints();
  }

  Future<void> _updateComplaintLikes(Complaint complaint) async {
    complaint.likes += 1;

    await updateComplaint(complaint);

    await _loadComplaints();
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
    _loadComplaints();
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
            padding: EdgeInsets.all(8.0),
            child: Column(
              children: [
                Icon(Icons.account_circle_sharp, size: 50, color: gray),
                Text(dev ? "Dev" : "Usuário", style: TextStyle(fontSize: 10)),
              ],
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,

            options: MapOptions(
              initialCenter: LatLng(-27.509364, 52.128928),
              initialZoom: _currentZoom,
              onPositionChanged: (position, hasGesture) {
                if (hasGesture && position.zoom != null) {
                  setState(() {
                    _currentZoom = position.zoom!;
                  });
                }
              },

              onTap: (tapPosition, point) {
                if (Distance().distance(point, _currentPosition!) < 50) {
                  setState(() {
                    tappedPoint = point;
                  });
                } else {
                  setState(() {
                    tappedPoint = null;
                  });
                }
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
                markers: List.generate(_complaints.length, (index) {
                  final complaint = _complaints[index];

                  return (complaint.likes < 15 && _currentZoom > 18.5 ||
                          complaint.likes >= 15 &&
                              complaint.likes < 30 &&
                              _currentZoom > 17 ||
                          complaint.likes >= 30 &&
                              complaint.likes < 40 &&
                              _currentZoom > 16.5 ||
                          complaint.likes >= 40 && _currentZoom > 15.8)
                      ? Marker(
                        point: LatLng(complaint.lat, complaint.lon),
                        width: 80,
                        height: 90,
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
                                    height: 600,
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
                                                    onTap: () async {
                                                      if (dev) {
                                                        await _updateComplaintStatus(
                                                          complaint,
                                                        );
                                                        setLocalState(() {});
                                                      }
                                                    },
                                                    child: Icon(
                                                      complaint.status == 1
                                                          ? Icons
                                                              .report_problem_rounded
                                                          : (complaint.status ==
                                                                  2
                                                              ? Icons.handyman
                                                              : Icons.stars),
                                                      color:
                                                          complaint.status == 1
                                                              ? Colors.red
                                                              : (complaint.status ==
                                                                      2
                                                                  ? Colors.amber
                                                                  : Colors
                                                                      .orange),
                                                      size: 30,
                                                    ),
                                                  ),
                                                  SizedBox(width: 10),

                                                  Text(
                                                    complaint.title,
                                                    style: TextStyle(
                                                      fontSize: 20,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: 16),
                                              complaint.status == 3
                                                  ? Text(
                                                    "Problema Resolvido",
                                                    style: TextStyle(
                                                      color: Colors.green,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  )
                                                  : SizedBox(),
                                              Text(complaint.description),
                                              if (complaint.image != null)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        bottom: 16.0,
                                                      ),
                                                  child: ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8.0,
                                                        ),
                                                    child: Image.memory(
                                                      complaint.image!,
                                                      height: 150,
                                                      width: double.infinity,
                                                      fit: BoxFit.cover,
                                                    ),
                                                  ),
                                                ),
                                              Spacer(),
                                              dev
                                                  ? ElevatedButtonTheme(
                                                    data: ElevatedButtonThemeData(
                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor:
                                                            darkBlue,
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                10,
                                                              ),
                                                        ),
                                                      ),
                                                    ),
                                                    child: ElevatedButton(
                                                      onPressed: () async {
                                                        await _updateComplaintStatus(
                                                          complaint,
                                                        );
                                                        setLocalState(() {});
                                                      },
                                                      child: Text(
                                                        'Atualizar Status',
                                                        style: TextStyle(
                                                          color: background,
                                                          fontSize: 14,
                                                        ),
                                                      ),
                                                    ),
                                                  )
                                                  : SizedBox(),

                                              SizedBox(height: 12),
                                              Text(
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                                'Likes: ${complaint.likes.toString()}',
                                              ),
                                              const SizedBox(height: 10),
                                              ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: lightBlue,
                                                  padding: const EdgeInsets.all(
                                                    20,
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          15,
                                                        ),
                                                  ),
                                                ),
                                                onPressed: () async {
                                                  await _updateComplaintLikes(
                                                    complaint,
                                                  );
                                                  setLocalState(() {});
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
                              /*Icon(
                                complaint.status == 1
                                    ? Icons.report_problem_rounded
                                    : (complaint.status == 2
                                        ? Icons.handyman
                                        : Icons.stars),
                                color:
                                    complaint.status == 1
                                        ? Colors.red
                                        : (complaint.status == 2
                                            ? Colors.orange
                                            : Colors.green),
                                size:
                                    complaint.likes
                                        .toDouble()
                                        .clamp(20, 40)
                                        .toDouble(),
                              ),*/
                              Image.asset(
                                height:
                                    complaint.likes
                                        .toDouble()
                                        .clamp(30, 50)
                                        .toDouble(),
                                complaint.status == 1
                                    ? 'assets/ProblemPin.png'
                                    : (complaint.status == 2
                                        ? 'assets/WorkPin.png'
                                        : 'assets/StarPin.png'),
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
                                  complaint.title,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      : Marker(child: Text(""), point: LatLng(0, 0));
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
                            height: 600,
                            width: 300,
                            child: Padding(
                              padding: EdgeInsets.all(16.0),
                              child: StatefulBuilder(
                                builder: (context, setLocalState) {
                                  return Column(
                                    children: [
                                      Text(
                                        'Relatar Problema',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: 16),
                                      SizedBox(
                                        width: 300,
                                        child: TextField(
                                          controller: _titleController,
                                          decoration: InputDecoration(
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              borderSide: BorderSide.none,
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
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
                                          maxLines: 4,
                                          minLines: 1,
                                          decoration: InputDecoration(
                                            focusColor: darkBlue,

                                            enabledBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              borderSide: BorderSide.none,
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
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
                                      SizedBox(height: 16),
                                      ElevatedButtonTheme(
                                        data: ElevatedButtonThemeData(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: darkBlue,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                          ),
                                        ),
                                        child: ElevatedButton(
                                          onPressed: () {
                                            _selecionarArquivo().then((value) {
                                              setLocalState(() {});
                                            });
                                          },
                                          child: Text(
                                            'Escolher Arquivo',
                                            style: TextStyle(
                                              color: background,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 6),
                                      if (_selectedFile != null)
                                        SizedBox(
                                          width: 200,
                                          child: Image.memory(
                                            _selectedFile!.bytes!,
                                            height: 150,
                                          ),
                                        )
                                      else
                                        Text(
                                          'Nenhum arquivo selecionado',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(fontSize: 12),
                                        ),
                                      Spacer(),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: lightBlue,
                                          padding: const EdgeInsets.all(20),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              15,
                                            ),
                                          ),
                                        ),
                                        onPressed: () async {
                                          setState(() {
                                            if (_titleController.text.length >
                                                20) {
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
                                              final newComplaint = Complaint(
                                                title: _titleController.text,
                                                description:
                                                    _descriptionController.text,
                                                lat: tappedPoint!.latitude,
                                                lon: tappedPoint!.longitude,
                                                likes: 0,
                                                status: 1,
                                                image: _selectedFile?.bytes,
                                              );
                                              _insertNewComplaint(
                                                (newComplaint),
                                              );

                                              _selectedFile = null;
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
