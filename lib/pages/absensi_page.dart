import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

class AbsensiPage extends StatefulWidget {
  const AbsensiPage({super.key});

  @override
  _AbsensiPageState createState() => _AbsensiPageState();
}

class _AbsensiPageState extends State<AbsensiPage> {
  GoogleMapController? _mapController;
  Position? _currentPosition;
  File? _fotoFile;

  final picker = ImagePicker();
  String? _lokasiDipilih;
  final List<String> lokasiKantor = ["Kantor Pusat", "Cabang A", "Cabang B"];

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // cek service
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    // cek permission
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
        'Location permissions are permanently denied, cannot request.',
      );
    }

    // kalau lolos, ambil lokasi
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() {
      _currentPosition = position;
    });
  }

  Future<void> _ambilFoto() async {
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() {
        _fotoFile = File(pickedFile.path);
      });
    }
  }

  void _submitAbsen() {
    if (_currentPosition == null ||
        _fotoFile == null ||
        _lokasiDipilih == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Lengkapi data dulu")));
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Absen di $_lokasiDipilih\nLat: ${_currentPosition!.latitude}, Lng: ${_currentPosition!.longitude}",
        ),
      ),
    );

    // TODO: Kirim data ke server (foto + lokasi + koordinat)
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Absensi")),
      body: Column(
        children: [
          // Dropdown Lokasi Kantor
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: DropdownButtonFormField<String>(
              decoration: InputDecoration(border: OutlineInputBorder()),
              hint: Text("Pilih Lokasi Kantor"),
              initialValue: _lokasiDipilih,
              items: lokasiKantor
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) {
                setState(() {
                  _lokasiDipilih = val;
                });
              },
            ),
          ),

          // Map
          Expanded(
            child: _currentPosition == null
                ? Center(child: CircularProgressIndicator())
                : GoogleMap(
                    onMapCreated: (controller) => _mapController = controller,
                    initialCameraPosition: CameraPosition(
                      target: LatLng(
                        _currentPosition!.latitude,
                        _currentPosition!.longitude,
                      ),
                      zoom: 16,
                    ),
                    markers: {
                      Marker(
                        markerId: MarkerId("lokasi_saya"),
                        position: LatLng(
                          _currentPosition!.latitude,
                          _currentPosition!.longitude,
                        ),
                        infoWindow: InfoWindow(title: "Lokasi Anda"),
                      ),
                    },
                  ),
          ),

          // Foto + tombol ambil foto
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                _fotoFile != null
                    ? Image.file(_fotoFile!, height: 120)
                    : Container(
                        height: 120,
                        color: Colors.grey[300],
                        child: Center(child: Text("Belum ada foto")),
                      ),
                ElevatedButton.icon(
                  onPressed: _ambilFoto,
                  icon: Icon(Icons.camera_alt),
                  label: Text("Ambil Foto"),
                ),
              ],
            ),
          ),

          // Tombol Absen
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: ElevatedButton(
              onPressed: _submitAbsen,
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 48),
              ),
              child: Text("Absen Sekarang"),
            ),
          ),
        ],
      ),
    );
  }
}
