import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_google_maps_webservices/directions.dart' as direction;
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart' as poly;
import 'package:flutter_svg/svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:jai/core/const.dart';
import 'package:jai/core/utils/bitDescription.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/branches/branch_cubit.dart';
import 'package:jai/cubit/branches/branches_cubit.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_card.dart';
import 'package:jai/models/branch_model.dart';
import 'package:jai/providers/app_provider.dart';

class OnMyWayMapScreen extends StatefulWidget {
  const OnMyWayMapScreen(
      {super.key, required this.startLocation, required this.endLocation});

  final LatLng startLocation;
  final LatLng endLocation;

  @override
  State<OnMyWayMapScreen> createState() => _OnMyWayMapScreenState();
}

class _OnMyWayMapScreenState extends State<OnMyWayMapScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  List<Marker> _myMarker = [];
  late Uint8List _startLocationMarkerIcon;
  late Uint8List _endLocationMarkerIcon;
  bool _isLoading = false;
  bool _navigationMode = false;
  LatLng? _currentLocation;
  List<LatLng> polylineCoordinates = [];
  Set<Polyline> polyLines = {};
  BranchModel? _selectedBranch;
  GoogleMapController? _mapController;
  StreamSubscription<Position>? _geoLocatorLocationSubscription;

  @override
  void initState() {
    super.initState();
    _dio = Dio();
    _getLocation();
  }

  _enableNavigationMode() {
    _navigationMode = !_navigationMode;
    setState(() {});
    if (_navigationMode) {
      _geoLocatorLocationSubscription =
          Geolocator.getPositionStream().listen((position) {
        _currentLocation = LatLng(position.latitude, position.longitude);

        _updateMapCamera(_currentLocation!);
      });
    } else {
      _geoLocatorLocationSubscription?.cancel();
    }
  }

  Future<void> _getLocation() async {
    try {
      _isLoading = true;
      setState(() {});
      LocationPermission permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        Position position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high);
        _currentLocation = LatLng(position.latitude, position.longitude);
        _startLocationMarkerIcon =
            (await getBytesFromAsset('start_location'.toPng, 24))!;
        _endLocationMarkerIcon =
            (await getBytesFromAsset('end_location'.toPng, 24))!;

        await _loadMarkers();
        // _handleTap(_currentLocation!);
        await _getDirections();
        _isLoading = false;
        if (mounted) setState(() {});
      } else {
        _isLoading = false;
        if (mounted) setState(() {});
      }
    } catch (e) {
      _isLoading = false;
      if (mounted) setState(() {});
    }
  }

  void _updateMapCamera(LatLng newLocation) {
    if (_mapController != null) {
      // _handleTap(newLocation, isUpdate: true);
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: newLocation,

            ///TODO: make it 15.0
            zoom: 15.0,
          ),
        ),
      );
      setState(() {});
    } else {
      Future.delayed(const Duration(milliseconds: 500), () {
        _updateMapCamera(newLocation);
      });
    }
  }

  Future<Uint8List?> getBytesFromAsset(String path, int width) async {
    ByteData data = await rootBundle.load(path);
    ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List(),
        targetWidth: width);
    ui.FrameInfo fi = await codec.getNextFrame();
    return (await fi.image.toByteData(format: ui.ImageByteFormat.png))
        ?.buffer
        .asUint8List();
  }

  _handleTap(LatLng tappedPoint, {bool isUpdate = false}) async {
    if (isUpdate) {
      // _myMarker.removeWhere(
      //     (mark) => mark.markerId == const MarkerId('currentLocation'));
      //
      // _myMarker.insert(
      //     0,
      //     Marker(
      //       markerId:
      //           const MarkerId('currentLocation'), //tappedPoint.toString()
      //       position: tappedPoint,
      //     ));
      //
      // setState(() {});
      return;
    }

    // _currentLocation = tappedPoint;
    _myMarker = [];

    await _loadMarkers();
    await Future.delayed(const Duration(seconds: 2));

    // _myMarker.insert(
    //     0,
    //     Marker(
    //       markerId: const MarkerId('currentLocation'), //tappedPoint.toString()
    //       position: tappedPoint,
    //     ));

    // _myMarker.add(Marker(
    //   markerId: const MarkerId('Start'),
    //   position: widget.startLocation,
    //   infoWindow: InfoWindow(title: tr('starting_point')),
    //   icon: BitmapDescriptor.fromBytes(_startLocationMarkerIcon),
    // ));
    // _myMarker.add(Marker(
    //   markerId: const MarkerId('End'),
    //   position: widget.endLocation, // End point coordinates
    //   infoWindow: InfoWindow(title: tr('arrival_point')),
    //   icon: BitmapDescriptor.fromBytes(_endLocationMarkerIcon),
    // ));

    setState(() {});
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    if (!_controller.isCompleted) {
      _controller.complete(controller);
    }
    setState(() {});
  }

  _getDirections() async {
    try {
      _isLoading = true;
      setState(() {});
      final directions = direction.GoogleMapsDirections(apiKey: mapKey);
      direction.DirectionsResponse response = await directions.directions(
        direction.Location(
            lat: widget.startLocation.latitude,
            lng: widget.startLocation.longitude),
        direction.Location(
            lat: widget.endLocation.latitude,
            lng: widget.endLocation.longitude),
        travelMode: direction.TravelMode.driving,
      );

      if (response.isOkay) {
        poly.PolylineResult result =
            await poly.PolylinePoints().getRouteBetweenCoordinates(
                googleApiKey: mapKey,
                request: poly.PolylineRequest(
                  origin: poly.PointLatLng(widget.startLocation.latitude,
                      widget.startLocation.longitude),
                  destination: poly.PointLatLng(widget.endLocation.latitude,
                      widget.endLocation.longitude),
                  mode: poly.TravelMode.driving,
                ));

        if (result.points.isNotEmpty) {
          for (var point in result.points) {
            polylineCoordinates.add(LatLng(point.latitude, point.longitude));
          }

          setState(() {
            Polyline polyline = Polyline(
                polylineId: const PolylineId('poly'),
                color: Theme.of(context).primaryColor,
                points: polylineCoordinates,
                width: 5);
            polyLines.add(polyline);
          });
        }
      }
    } catch (e) {
      _isLoading = false;
      if (mounted) setState(() {});
    }
  }

  late Dio _dio;

  Future<void> _loadMarkers() async {
    _isLoading = true;
    setState(() {});
    final cubit = BranchesCubit.get(context);

    cubit.mapBranches?.forEach((branch) {
      _addMarker(branch);
    });
  }

  Future<void> _addMarker(BranchModel branch) async {
    // Fetch image bytes using Dio
    Response<List<int>> response = await _dio.get<List<int>>(branch.logo ?? '',
        options: Options(responseType: ResponseType.bytes));

    // Create marker
    final Uint8List markerIcon = Uint8List.fromList(response.data!);

    // final Uint8List resizedMarkerIcon = await _resizeImage(markerIcon);
    final Uint8List circularMarkerIcon =
        await _fetchAndResizeCircularImage(markerIcon);
    final MarkerId markerId = MarkerId(branch.id.toString());
    final Marker marker = Marker(
      markerId: markerId,
      infoWindow: InfoWindow(title: branch.name),
      position: LatLng(double.parse(branch.addressLat ?? '0'),
          double.parse(branch.addressLong ?? '0')),
      // icon: BitmapDescriptor.fromBytes(markerIcon),
      icon: BitmapDescriptor.bytes(circularMarkerIcon),
      onTap: () async {
        _selectedBranch = null;
        setState(() {});
        await Future.delayed(const Duration(milliseconds: 500));
        _selectedBranch = branch;
        setState(() {});
      },
    );

    setState(() {
      _myMarker.add(marker);
    });
    debugPrint('mqrkererer ${_myMarker.length}');
  }

  Future<Uint8List> _fetchAndResizeCircularImage(Uint8List imageData) async {
    List<int> resizedImage = await FlutterImageCompress.compressWithList(
      imageData,
      minWidth: 120, // Width of your marker
      minHeight: 120, // Height of your marker
      quality: 100, // Image quality
    );

    return _convertToCircle(Uint8List.fromList(resizedImage));
  }

  Future<Uint8List> _convertToCircle(Uint8List imageData) async {
    // Load the image from the imageData
    final ui.Codec codec = await ui.instantiateImageCodec(imageData);
    final ui.FrameInfo frame = await codec.getNextFrame();
    final ui.Image image = frame.image;

    final double size = 60.0; // Ensure the marker fits within 120x120

    // Create a circular canvas
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    final Paint paint = Paint()..isAntiAlias = true;

    // Draw the image inside a circular clip
    final Rect rect = Rect.fromLTWH(0, 0, size, size);
    canvas.drawCircle(
      Offset(size / 2, size / 2),
      size / 2,
      paint,
    );

    // Clip the circle and draw the image into the circular area
    canvas.clipPath(Path()..addOval(rect));
    paintImage(
      canvas: canvas,
      rect: rect,
      image: image,
      fit: BoxFit.cover,
    );

    // Convert the circular canvas to an image
    final ui.Image circularImage = await pictureRecorder.endRecording().toImage(
          size.toInt(),
          size.toInt(),
        );

    // Convert the ui.Image to bytes (Uint8List)
    final ByteData? byteData =
        await circularImage.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  Future<Uint8List> _resizeImage(Uint8List imageData) async {
    // Resize the image to desired dimensions
    List<int> compressedImage = await FlutterImageCompress.compressWithList(
      imageData,
      minHeight: 120, // Set your desired height
      minWidth: 120, // Set your desired width
      quality: 100, // Set quality factor
    );
    return Uint8List.fromList(compressedImage);
  }

  @override
  void dispose() {
    _geoLocatorLocationSubscription?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _isLoading
              ? Center(
                  child: Platform.isAndroid
                      ? const CircularProgressIndicator()
                      : const CupertinoActivityIndicator(),
                )
              : GoogleMap(
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  mapToolbarEnabled: false,
                  // markers: Set.from(_myMarker),
                  markers: {
                    ..._myMarker.map((marker) => marker),
                    Marker(
                      markerId: const MarkerId(
                          'currentLocation'), //tappedPoint.toString()
                      position: _currentLocation!,
                    ),
                    Marker(
                      markerId: const MarkerId('Start'),
                      position: widget.startLocation,
                      infoWindow: InfoWindow(title: tr('starting_point')),
                      icon: BitmapDescriptor.bytes(_startLocationMarkerIcon),
                    ),
                    Marker(
                      markerId: const MarkerId('End'),
                      position: widget.endLocation, // End point coordinates
                      infoWindow: InfoWindow(title: tr('arrival_point')),
                      icon: BitmapDescriptor.bytes(_endLocationMarkerIcon),
                    ),
                  },
                  zoomControlsEnabled: false,
                  // onCameraMove: (CameraPosition p) =>
                  //     _handleTap(p.target, isUpdate: true),
                  polylines: polyLines,
                  initialCameraPosition: CameraPosition(
                    target: _currentLocation ??
                        const LatLng(
                          29.9728896,
                          31.2377344,
                        ),

                    ///TODO: make it 15.0
                    zoom: 10.0,
                  ),
                  onMapCreated: _onMapCreated,
                ),
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: SvgPicture.asset(
                        'arrow_back'.toSvg,
                        matchTextDirection: true,
                      ),
                    ),
                    Text(
                      tr('my_way'),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
                          fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 30, horizontal: 16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          InkWell(
                            onTap: _enableNavigationMode,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: _navigationMode
                                    ? Theme.of(context).colorScheme.secondary
                                    : Theme.of(context).primaryColor,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _navigationMode
                                        ? Icons.location_disabled
                                        : Icons.location_searching,
                                    color: Theme.of(context).cardColor,
                                    size: 20,
                                  ),
                                  6.pw,
                                  Text(
                                    tr(_navigationMode ? 'stop' : 'start'),
                                    style: Theme.of(context)
                                        .textTheme
                                        .displaySmall
                                        ?.copyWith(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_selectedBranch != null) ...{
                        24.ph,
                        BlocProvider<BranchCubit>(
                          create: (_) => BranchCubit(_selectedBranch!),
                          child: const RestaurantCard(
                            fromMap: true,
                          ),
                        ),
                      }
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
