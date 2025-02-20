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
    _getLocation();
  }

  Future<void> _getLocation({LatLng? searchedLocation}) async {
    try {
      _isLoading = true;
      setState(() {});

      LocationPermission permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _isLoading = false;
        _selectedLocation = null;
        _showLocationDeniedDialog();
        setState(() {});
        return;
      } else if (permission == LocationPermission.deniedForever) {
        _isLoading = false;
        _selectedLocation = null;
        _showLocationSettingsDialog();
        setState(() {});
        return;
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        if (searchedLocation != null) {
          _selectedLocation = searchedLocation;
          _handleTap(_selectedLocation!);
        } else {
          Position position = await Geolocator.getCurrentPosition();
          _selectedLocation = LatLng(position.latitude, position.longitude);
          _handleTap(_selectedLocation!);
        }
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      _isLoading = false;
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
          : (_selectedLocation == null && !_isLoading)
              ? OpenLocationWidget(
                  onClick: _getLocation,
                )
              : Stack(
                  children: [
                    GoogleMap(
                      mapType: MapType.normal,
                      myLocationEnabled: true,
                      myLocationButtonEnabled: false,
                      mapToolbarEnabled: false,
                      zoomControlsEnabled: false,
                      onCameraIdle: _onCameraIdle,
                      markers: _markers,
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
                ),
    );
  }
}
