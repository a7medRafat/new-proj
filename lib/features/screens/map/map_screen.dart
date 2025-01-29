import 'dart:async';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:jai/core/const.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/core/widgets/open_location_widget.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';
import 'package:logger/logger.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  Marker _myLocationMarker = const Marker(markerId: MarkerId('my_location'));
  final Set<Marker> _markers = {};
  String? _location;
  bool _isLoading = true;
  bool _isLocationChangeLoading = false;
  LatLng? _selectedLocation;
  final TextEditingController _locationController = TextEditingController();
  final Logger logger = Logger();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      _getLocation();
    });
  }

  // Future<LatLng?> getSavedLatLng() async {
  //   try {
  //     final sharedPreferences = await SharedPreferences.getInstance();

  //     final latitude =
  //         sharedPreferences.getDouble(AppConstants.userLocationLatitudeKey);
  //     final longitude =
  //         sharedPreferences.getDouble(AppConstants.userLocationLongitudeKey);

  //     if (latitude != null && longitude != null) {
  //       return LatLng(latitude, longitude);
  //     }
  //   } catch (e) {
  //     logger.d('Error retrieving saved LatLng: $e');
  //   }
  //   return null;
  // }

  // Future<void> saveLatLng(LatLng? latLng) async {
  //   final SharedPreferences sharedPreferences =
  //       await SharedPreferences.getInstance();

  //   if (latLng != null) {
  //     await sharedPreferences.setDouble(
  //         AppConstants.userLocationLatitudeKey, latLng.latitude);
  //     await sharedPreferences.setDouble(
  //         AppConstants.userLocationLongitudeKey, latLng.longitude);
  //   }

  //   logger.d('Location saved: (${latLng?.latitude}, ${latLng?.longitude})');
  // }

  Future<void> _getLocation({LatLng? searchedLocation}) async {
    try {
      // final LatLng? savedLocation = await getSavedLatLng();
      _isLoading = true;
      setState(() {});

      if (searchedLocation != null) {
        await Future.delayed(const Duration(milliseconds: 300));
        _selectedLocation = searchedLocation;

        _handleTap(_selectedLocation!);
        _isLoading = false;
        if (mounted) {
          setState(() {});
        } else {
          _isLoading = false;
          if (mounted) setState(() {});
        }
      } else {
        LocationPermission permission = await Geolocator.requestPermission();

        if (permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always) {
          Position position = await Geolocator.getCurrentPosition(
              desiredAccuracy: LocationAccuracy.high);
          // if (savedLocation != null) {
          //   _isLoading = false;
          //   _selectedLocation = savedLocation;
          //   _handleTap(_selectedLocation!);
          //   if (mounted) setState(() {});
          // } else {
          _selectedLocation = LatLng(position.latitude, position.longitude);
          _handleTap(_selectedLocation!);
          _isLoading = false;
          if (mounted) setState(() {});
          // }
        } else {
          _isLoading = false;
          if (mounted) setState(() {});
        }
      }
    } catch (e) {
      _isLoading = false;
      if (mounted) setState(() {});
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

  _handleTap(LatLng tappedPoint) async {
    _selectedLocation = tappedPoint;

    final updatedMarker = _myLocationMarker.copyWith(
      positionParam: tappedPoint,
    );

    _markers.remove(_myLocationMarker);
    _markers.add(updatedMarker);
    _myLocationMarker = updatedMarker;

    setState(() {});
  }

  void _onMapCreated(GoogleMapController controller) {
    if (!_controller.isCompleted) {
      _controller.complete(controller);
    }
  }

  void _onCameraIdle() async {
    try {
      _isLocationChangeLoading = true;
      setState(() {});
      final position = _selectedLocation;

      if (!mounted) return;

      _location = await Utils.getLocationName(
        position!.latitude,
        position.longitude,
      );

      _isLocationChangeLoading = false;
      setState(() {});
    } catch (e) {
      logger.d('Location Camera Error:$e');
    }
  }

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('get_location'),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
                fontWeight: FontWeight.w700)),
        leading: const Back(),
      ),
      body: _isLoading
          ? const AppProgressBar()
          : _selectedLocation != null
              ? Stack(
                  children: [
                    GoogleMap(
                      myLocationEnabled: true,
                      myLocationButtonEnabled: false,
                      mapToolbarEnabled: false,
                      onCameraIdle: _onCameraIdle,
                      markers: _markers,
                      zoomControlsEnabled: false,
                      onCameraMove: (CameraPosition p) => _handleTap(p.target),
                      initialCameraPosition: CameraPosition(
                        target: _selectedLocation ??
                            const LatLng(
                              29.9728896,
                              31.2377344,
                            ),
                        zoom: 14.0,
                      ),
                      onMapCreated: _onMapCreated,
                    ),
                    SafeArea(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            children: [
                              const SizedBox(height: 20),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                child: GooglePlaceAutoCompleteTextField(
                                  textEditingController: _locationController,
                                  boxDecoration:
                                      const BoxDecoration(border: null),
                                  googleAPIKey: mapKey,
                                  inputDecoration: InputDecoration(
                                    filled: true,
                                    fillColor: Theme.of(context)
                                        .scaffoldBackgroundColor,
                                    hintText: tr('search_text'),
                                    prefixIcon: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: SvgPicture.asset(
                                          'search_circle'.toSvg),
                                    ),
                                  ),
                                  debounceTime: 800,
                                  countries: const ["sa", "eg"],
                                  isLatLngRequired: true,
                                  getPlaceDetailWithLatLng:
                                      (Prediction prediction) {
                                    _getLocation(
                                        searchedLocation: LatLng(
                                            double.parse(prediction.lat!),
                                            double.parse(prediction.lng!)));
                                  },
                                  itemClick: (Prediction prediction) {
                                    _locationController.text =
                                        prediction.description!;
                                    _locationController.selection =
                                        TextSelection.fromPosition(TextPosition(
                                            offset: prediction
                                                .description!.length));
                                  },
                                  itemBuilder:
                                      (context, index, Prediction prediction) {
                                    return Container(
                                      padding: const EdgeInsets.all(10),
                                      child: Row(
                                        children: [
                                          SvgPicture.asset(
                                              'location_icon'.toSvg),
                                          const SizedBox(width: 7),
                                          Expanded(
                                              child: Text(
                                                  prediction.description ?? ""))
                                        ],
                                      ),
                                    );
                                  },
                                  seperatedBuilder: const Divider(),
                                  isCrossBtnShown: true,
                                ),
                              ),
                            ],
                          ),
                          if (_isLocationChangeLoading)
                            Expanded(
                              child: const AppProgressBar(),
                            )
                          else
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      color: Theme.of(context).cardColor,
                                    ),
                                    child: Row(
                                      children: [
                                        InkWell(
                                          onTap: _getLocation,
                                          child: SvgPicture.asset(
                                              'active_location'.toSvg),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: _selectedLocation == null &&
                                                  !_isLoading
                                              ? Text(
                                                  tr('location_validation'),
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelLarge
                                                      ?.copyWith(
                                                          fontSize: Dimensions
                                                              .FONT_SIZE_EXTRA_LARGE,
                                                          fontWeight:
                                                              FontWeight.w700),
                                                  textAlign: TextAlign.center,
                                                )
                                              : Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Text(
                                                      _location ?? '',
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .bodyLarge
                                                          ?.copyWith(
                                                              fontSize: Dimensions
                                                                  .FONT_SIZE_DEFAULT,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700),
                                                      softWrap: true,
                                                    ),
                                                  ],
                                                ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  CustomButton(
                                    onTap: () {
                                      Navigator.pop(context, _selectedLocation);
                                    },
                                    title: tr('confirm'),
                                  ),
                                  const SizedBox(height: 32),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                )
              : OpenLocationWidget(
                  onClick: _getLocation,
                ),
    );
  }
}
