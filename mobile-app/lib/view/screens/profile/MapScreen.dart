import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_google_maps_webservices/places.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

class MapScreen extends StatefulWidget {
  const MapScreen({Key? key, required this.mapKey}) : super(key: key);
  final String mapKey;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  CameraPosition? _cameraPosition;
  GoogleMapController? _controller;

  String? latitude, longitude;
  bool isLoading = false;

  TextEditingController searchController = TextEditingController();
  TextEditingController searchLcontroller = TextEditingController();

  List<Placemark>? placemarks;
  List<Prediction> _predictionList = [];
  Position? newLocalData;

  final GeolocatorPlatform _geolocatorPlatform = GeolocatorPlatform.instance;

  @override
  void initState() {
    super.initState();
    getUserCurrentLocation();
  }

  Future<void> getUserCurrentLocation() async {
    bool isAllowed = await checkPermission();
    if (isAllowed) {
      try {
        Position newLocalData = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high);
        latitude = newLocalData.latitude.toString();
        longitude = newLocalData.longitude.toString();

        placemarks = await placemarkFromCoordinates(
            newLocalData.latitude, newLocalData.longitude);

        if (placemarks != null && placemarks!.isNotEmpty) {
          searchController.text = formatAddress(placemarks!.first);
        }

        setState(() {});
      } catch (e) {
        Fluttertoast.showToast(msg: "Failed to get location: $e");
      }
    }
  }

  Future<bool> checkPermission() async {
    bool serviceEnabled = await _geolocatorPlatform.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Fluttertoast.showToast(msg: 'Please enable location service');
      return false;
    }

    LocationPermission permission = await _geolocatorPlatform.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await _geolocatorPlatform.requestPermission();
      if (permission == LocationPermission.denied) {
        Fluttertoast.showToast(msg: 'Please allow the location');
        return false;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      await _geolocatorPlatform.openAppSettings();
      return false;
    }
    return true;
  }

  String formatAddress(Placemark place) {
    return "${place.name ?? ''}"
        "${place.subThoroughfare != null && place.subThoroughfare!.isNotEmpty ? ', ${place.subThoroughfare}' : ''}"
        "${place.thoroughfare != null && place.thoroughfare!.isNotEmpty ? ', ${place.thoroughfare}' : ''}"
        "${place.subLocality != null && place.subLocality!.isNotEmpty ? ', ${place.subLocality}' : ''}"
        "${place.locality != null && place.locality!.isNotEmpty ? ', ${place.locality}' : ''}"
        "${place.administrativeArea != null && place.administrativeArea!.isNotEmpty ? ', ${place.administrativeArea}' : ''}"
        "${place.postalCode != null && place.postalCode!.isNotEmpty ? ' ${place.postalCode}' : ''}"
        "${place.country != null && place.country!.isNotEmpty ? ', ${place.country}' : ''}";
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
          body: latitude == null || longitude == null
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.green))
              : Stack(
                  children: [
                    GoogleMap(
                      mapType: MapType.normal,
                      initialCameraPosition: CameraPosition(
                        target: LatLng(
                            double.parse(latitude!), double.parse(longitude!)),
                        zoom: 15,
                      ),
                      zoomControlsEnabled: false,
                      compassEnabled: false,
                      indoorViewEnabled: true,
                      mapToolbarEnabled: true,
                      onCameraIdle: () {
                        updatePosition(_cameraPosition);
                      },
                      onCameraMove: (position) {
                        _cameraPosition = position;
                      },
                      onMapCreated: (GoogleMapController controller) {
                        _controller = controller;
                      },
                    ),

                    // 🔹 Top Search Bar
                    Positioned(
                      top: 40,
                      left: 10,
                      right: 10,
                      child: InkWell(
                        onTap: () => _openSearchDialog(context, _controller),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 18.0),
                          margin: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 23.0),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Colors.black54),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.7,
                                  child: Text(
                                    searchController.text,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.search,
                                size: 20,
                                color: Colors.black,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // 🔹 Bottom Buttons
                    Positioned(
                      bottom: 20,
                      right: 0,
                      left: 0,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Current Location Button
                          Align(
                            alignment: Alignment.centerRight,
                            child: InkWell(
                              onTap: () async {
                                getCurrentLocation();
                              },
                              child: Container(
                                width: 50,
                                height: 50,
                                margin: const EdgeInsets.only(
                                    right: 20, bottom: 10),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: Colors.white,
                                ),
                                child: const Icon(
                                  Icons.my_location,
                                  color: Colors.blueAccent,
                                  size: 35,
                                ),
                              ),
                            ),
                          ),

                          // Confirm Location Button
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 20),
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFF1A5D2B),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () {
                                if (placemarks != null &&
                                    _cameraPosition != null) {
                                  Navigator.pop(context, {
                                    "latitude":
                                        _cameraPosition!.target.latitude,
                                    "longitude":
                                        _cameraPosition!.target.longitude,
                                    "address": searchController.text,
                                    "city": placemarks?.first.locality ?? "",
                                    "pincode":
                                        placemarks?.first.postalCode ?? "",
                                    "state":
                                        placemarks?.first.administrativeArea ??
                                            "",
                                  });
                                }
                              },
                              // icon: const Icon(Icons.check, color: Colors.white),
                              label: const Text(
                                "Confirm Location",
                                style: TextStyle(
                                    color: Colors.white, fontSize: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Center(
                      child: Icon(
                        Icons.location_on,
                        color: Color(0xFF1A5D2B),
                        size: 50,
                      ),
                    ),
                    if (isLoading)
                      const Center(
                        child: CircularProgressIndicator(
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Color(0xFF1A5D2B)),
                        ),
                      ),
                  ],
                )),
    );
  }

  /// 🔹 Update position with full address
  updatePosition(CameraPosition? position) async {
    if (position == null) return;

    setState(() => isLoading = true);

    List<Placemark> placemarks2 = await placemarkFromCoordinates(
        position.target.latitude, position.target.longitude);

    Placemark place = placemarks2.first;

    String fullAddress = formatAddress(place);

    searchController.text = fullAddress;
    placemarks = placemarks2;

    setState(() => isLoading = false);
  }

  void _openSearchDialog(
      BuildContext context, GoogleMapController? mapController) async {
    showDialog(context: context, builder: (context) => locationSearch());
  }

  Widget locationSearch() {
    return Container(
      margin: const EdgeInsets.only(top: 80, left: 20, right: 20),
      alignment: Alignment.topCenter,
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: SizedBox(
            width: double.infinity,
            child: TypeAheadField(
              controller: searchLcontroller,
              builder: (context, controller, focusNode) {
                return TextFormField(
                  controller: controller,
                  focusNode: focusNode,
                  textInputAction: TextInputAction.search,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  keyboardType: TextInputType.streetAddress,
                  decoration: InputDecoration(
                    fillColor: Colors.white,
                    hintText: 'Search Location',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              },
              suggestionsCallback: (pattern) async {
                return searchLocation(context, pattern);
              },
              itemBuilder: (context, Prediction suggestion) {
                return Container(
                  color: Colors.white,
                  child: ListTile(
                    leading: const Icon(Icons.location_on),
                    title: Text(suggestion.description ?? ""),
                  ),
                );
              },
              onSelected: (Prediction suggestion) {
                setLocation(
                    suggestion.placeId, suggestion.description, context);
                Navigator.pop(context);
              },
            )),
      ),
    );
  }

  Future<List<Prediction>> searchLocation(
      BuildContext context, String text) async {
    if (text.isEmpty) return [];

    var url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$text&key=${widget.mapKey}');
    var response = await http.get(url);

    if (response.statusCode == 200) {
      _predictionList = [];
      var result = jsonDecode(response.body);

      if (result['status'] == 'OK') {
        result['predictions'].forEach((prediction) =>
            _predictionList.add(Prediction.fromJson(prediction)));
      }
    }
    return _predictionList;
  }

  /// 🔹 Set location with full formatted_address from Google or Placemark
  void setLocation(
      String? placeID, String? address, BuildContext context) async {
    if (placeID == null) return;

    setState(() => isLoading = true);

    var url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeID&key=${widget.mapKey}');
    var response = await http.get(url);

    PlacesDetailsResponse detail =
        PlacesDetailsResponse.fromJson(jsonDecode(response.body));

    double lat = detail.result.geometry!.location.lat;
    double lng = detail.result.geometry!.location.lng;

    placemarks = await placemarkFromCoordinates(lat, lng);

    String fullAddress =
        detail.result.formattedAddress ?? formatAddress(placemarks!.first);

    searchController.text = fullAddress;

    if (_controller != null) {
      _controller!.animateCamera(CameraUpdate.newCameraPosition(
          CameraPosition(target: LatLng(lat, lng), zoom: 17)));
    }

    setState(() => isLoading = false);
  }

  getCurrentLocation() async {
    setState(() => isLoading = true);

    LocationPermission permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      await Geolocator.requestPermission();
    } else if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
    } else {
      newLocalData = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      placemarks = await placemarkFromCoordinates(
          newLocalData!.latitude, newLocalData!.longitude);

      if (placemarks != null && placemarks!.isNotEmpty) {
        searchController.text = formatAddress(placemarks!.first);
      }

      _controller?.animateCamera(CameraUpdate.newCameraPosition(CameraPosition(
          target: LatLng(newLocalData!.latitude, newLocalData!.longitude),
          zoom: 17)));
    }
    setState(() => isLoading = false);
  }

  @override
  void dispose() {
    _controller?.dispose();
    searchController.dispose();
    searchLcontroller.dispose();
    super.dispose();
  }
}
