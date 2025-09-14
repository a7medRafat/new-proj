import 'dart:async';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_google_maps_webservices/directions.dart' as direction;
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart' as poly;
import 'package:flutter_svg/svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:jai/core/const.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/core/widgets/open_location_widget.dart';
import 'package:jai/cubit/branches/branch_cubit.dart';
import 'package:jai/cubit/branches/branches_cubit.dart';
import 'package:jai/features/screens/map/on_my_way_map_screen.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_card.dart';
import 'package:jai/models/branch_model.dart';
import 'package:logger/logger.dart';

export 'package:dio/dio.dart';

class OnMyWayMapScreen extends StatefulWidget {
  const OnMyWayMapScreen(
      {super.key, required this.startLocation, required this.endLocation});

  final LatLng startLocation;
  final LatLng endLocation;

  @override
  State<OnMyWayMapScreen> createState() => _OnMyWayMapScreenState();
}

class _OnMyWayMapScreenState extends State<OnMyWayMapScreen> {
  final Completer<GoogleMapController> _mapController = Completer();
  final List<Marker> _myMarker = [];
  late Uint8List _startLocationMarkerIcon;
  late Uint8List _endLocationMarkerIcon;
  final PageController _pageController = PageController(viewportFraction: 0.85);
  int _currentPage = 0;
  final logger = Logger();
  bool _isLoading = false;
  bool _navigationMode = false;
  LatLng? _currentLocation;
  List<LatLng> polylineCoordinates = [];
  Set<Polyline> polyLines = {};
  BranchModel? _selectedBranch;
  StreamSubscription<Position>? _geoLocatorLocationSubscription;

  @override
  void initState() {
    super.initState();
    _dio = Dio();
    _getLocation();
    if (BranchesCubit.get(context).mapBranches != null) {
      _selectedBranch = BranchesCubit.get(context).mapBranches?.first;
    }
  }

  _enableNavigationMode() {
    _navigationMode = !_navigationMode;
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
      if (permission == LocationPermission.denied) {
        _isLoading = false;
        _currentLocation = null;
        _showLocationDeniedDialog();
        setState(() {});
        return;
      } else if (permission == LocationPermission.deniedForever) {
        _isLoading = false;
        _currentLocation = null;
        _showLocationSettingsDialog();
        setState(() {});
        return;
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        Position position = await Geolocator.getCurrentPosition(
          locationSettings:
              const LocationSettings(accuracy: LocationAccuracy.high),
        );
        _currentLocation = LatLng(position.latitude, position.longitude);
        _startLocationMarkerIcon =
            (await getBytesFromAsset('start_location'.toPng, 24))!;
        _endLocationMarkerIcon =
            (await getBytesFromAsset('end_location'.toPng, 24))!;

        await _loadMarkers();
        await _getDirections();
        _isLoading = false;
        if (mounted) setState(() {});
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      _isLoading = false;
      logger.e(e.toString());
      if (mounted) setState(() {});
    }
  }

  void _showLocationSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr("location_access_denied"),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_LARGE,
                fontWeight: FontWeight.w800)),
        content: Text(tr("enable_permissions_from_settings"),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_LARGE,
                fontWeight: FontWeight.w500)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr("cancel")),
          ),
          TextButton(
            onPressed: () {
              Geolocator.openAppSettings();
              Navigator.pop(context);
            },
            child: Text(tr("open_settings")),
          ),
        ],
      ),
    );
  }

  void _showLocationDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('location_required'),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_LARGE,
                fontWeight: FontWeight.w800)),
        content: Text(tr("enable_location_services"),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_LARGE,
                fontWeight: FontWeight.w500)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr("okay")),
          ),
        ],
      ),
    );
  }

  Future<void> _updateMapCamera(LatLng newLocation) async {
    final GoogleMapController controller = await _mapController.future;

    await controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
            target: newLocation,
            zoom: calculateZoomLevel(
                myLat: widget.startLocation.latitude.toString(),
                myLng: widget.startLocation.longitude.toString(),
                branchLat: newLocation.latitude.toString(),
                branchLng: newLocation.longitude.toString())),
      ),
    );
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
    Response<List<int>> response = await _dio.get<List<int>>(branch.logo ?? '',
        options: Options(responseType: ResponseType.bytes));

    final Uint8List markerIcon = Uint8List.fromList(response.data!);

    final Uint8List circularMarkerIcon =
        await _fetchAndResizeCircularImage(markerIcon);
    final MarkerId markerId = MarkerId(branch.id.toString());
    final Marker marker = Marker(
      markerId: markerId,
      infoWindow: InfoWindow(title: branch.name),
      position: LatLng(double.parse(branch.addressLat ?? '0'),
          double.parse(branch.addressLong ?? '0')),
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
      minWidth: 120,
      minHeight: 120,
      quality: 100,
    );

    return _convertToCircle(Uint8List.fromList(resizedImage));
  }

  Future<Uint8List> _convertToCircle(Uint8List imageData) async {
    final ui.Codec codec = await ui.instantiateImageCodec(
      imageData,
      targetWidth: 60,
      targetHeight: 60,
    );
    final ui.FrameInfo frame = await codec.getNextFrame();
    final ui.Image image = frame.image;

    final double size = 60.0;

    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    final Paint paint = Paint()..isAntiAlias = true;

    final Path circlePath = Path()..addOval(Rect.fromLTWH(0, 0, size, size));

    canvas.clipPath(circlePath);

    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Rect.fromLTWH(0, 0, size, size),
      paint,
    );

    final ui.Image circularImage =
        await recorder.endRecording().toImage(size.toInt(), size.toInt());

    final ByteData? byteData =
        await circularImage.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  @override
  void dispose() {
    _geoLocatorLocationSubscription?.cancel();
    super.dispose();
  }

  double calculateZoomLevel({
    required String myLat,
    required String myLng,
    required String branchLat,
    required String branchLng,
  }) {
    double distance = Utils.calculateDistance(
      myLat: myLat,
      myLng: myLng,
      branchLat: branchLat,
      branchLng: branchLng,
    );

    return Utils.getZoomLevel(distance);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _isLoading
              ? Center(
                  child: const AppProgressBar(),
                )
              : (_currentLocation != null && !_isLoading)
                  ? GoogleMap(
                      mapType: MapType.normal,
                      myLocationEnabled: true,
                      myLocationButtonEnabled: false,
                      mapToolbarEnabled: false,
                      zoomControlsEnabled: false,
                      markers: {
                        ..._myMarker.map((marker) => marker),
                        Marker(
                          markerId: const MarkerId('currentLocation'),
                          position: _currentLocation!,
                        ),
                        Marker(
                          markerId: const MarkerId('Start'),
                          position: widget.endLocation,
                          infoWindow: InfoWindow(title: tr('starting_point')),
                          icon:
                              BitmapDescriptor.bytes(_startLocationMarkerIcon),
                        ),
                        Marker(
                          markerId: const MarkerId('End'),
                          position: widget.endLocation,
                          infoWindow: InfoWindow(title: tr('arrival_point')),
                          icon: BitmapDescriptor.bytes(_endLocationMarkerIcon),
                        ),
                      },
                      polylines: polyLines,
                      initialCameraPosition: CameraPosition(
                          target: widget.startLocation,
                          zoom: calculateZoomLevel(
                              myLat: widget.startLocation.latitude.toString(),
                              myLng: widget.startLocation.longitude.toString(),
                              branchLat: widget.endLocation.latitude.toString(),
                              branchLng:
                                  widget.endLocation.longitude.toString())),
                      onMapCreated: (GoogleMapController controller) {
                        _mapController.complete(controller);
                      },
                    )
                  : OpenLocationWidget(
                      onClick: _getLocation,
                    ),
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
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
                                  const SizedBox(width: 6),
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
                        const SizedBox(height: 24),
                        SizedBox(
                          height: 120,
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: BranchesCubit.get(context)
                                    .mapBranches
                                    ?.length ??
                                0,
                            onPageChanged: (index) {
                              setState(() {
                                _currentPage = index;
                                _currentLocation = LatLng(
                                    double.parse(BranchesCubit.get(context)
                                        .mapBranches![index]
                                        .addressLat!),
                                    double.parse(BranchesCubit.get(context)
                                        .mapBranches![index]
                                        .addressLong!));
                                _updateMapCamera(_currentLocation!);
                              });
                            },
                            itemBuilder: (context, index) {
                              bool isActive = index == _currentPage;
                              return Transform.scale(
                                scale: isActive ? 1 : 0.9,
                                child: BlocProvider(
                                  create: (_) => BranchCubit(),
                                  child: RestaurantCard(
                                    isGuest: false,
                                    showLoginDialog: () {},
                                    fromMap: true,
                                    branch: BranchesCubit.get(context)
                                        .mapBranches![index],
                                  ),
                                ),
                              );
                            },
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
