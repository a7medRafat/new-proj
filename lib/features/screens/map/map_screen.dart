import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:jai/core/const.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  // List<Marker> _myMarker = [];
  Marker _myLocationMarker = const Marker(markerId: MarkerId('my_location'));
  final Set<Marker> _markers = {};
  String? _search;
  String? _subLocality;
  String? _location;
  late Uint8List _markerIcon;
  bool _isLoading = false;
  bool _isLocationChangeLoading = false;
  LatLng? _selectedLocation;
  final TextEditingController _locationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      _getLocation();
    });
  }

  Future<void> _getLocation({LatLng? searchedLocation}) async {
    try {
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
          _selectedLocation = LatLng(position.latitude, position.longitude);

          _handleTap(_selectedLocation!);
          _isLoading = false;
          if (mounted) setState(() {});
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
    // _isLocationChangeLoading = true;
    // setState(() {});

    _selectedLocation = tappedPoint;

    final updatedMarker = _myLocationMarker.copyWith(
      positionParam: tappedPoint,
    );

    ///TODO: return if nothing happened
    _markers.remove(_myLocationMarker);
    _markers.add(updatedMarker);
    _myLocationMarker = updatedMarker;

    // _myMarker = [];
    // _myMarker.add(Marker(
    //   markerId: MarkerId(tappedPoint.toString()),
    //   position: tappedPoint,
    //   // icon: BitmapDescriptor.fromBytes(_markerIcon),
    // ));
    // setState(() {});

    // EasyDebounce.debounce('my-debouncer', const Duration(milliseconds: 500),
    //     () async {
    //   _isLocationChangeLoading = true;
    //   setState(() {});
    //   final placeMarks = await placemarkFromCoordinates(
    //     tappedPoint.latitude,
    //     tappedPoint.longitude,
    //     localeIdentifier: context.locale.languageCode,
    //   );
    //   _subLocality = placeMarks.first.locality;
    //   _location =
    //       '${isBlank(placeMarks.first.subLocality) ? '' : '${placeMarks.first.subLocality},'} ${placeMarks.first.street}';
    // });
    //
    // await Future.delayed(const Duration(milliseconds: 500));

    // _isLocationChangeLoading = false;
    setState(() {});
  }

  void _onMapCreated(GoogleMapController controller) {
    if (!_controller.isCompleted) {
      _controller.complete(controller);
    }
  }

  void _onCameraIdle() async {
    _isLocationChangeLoading = true;
    setState(() {});
    final position = _selectedLocation;

    if (!mounted) return;

    final List<Placemark> placeMarks = await placemarkFromCoordinates(
      position!.latitude,
      position.longitude,
      localeIdentifier: context.locale.languageCode,
    );

    if (placeMarks.isNotEmpty) {
      _subLocality = placeMarks.first.locality;
      _location = '${placeMarks.first.subLocality}, ${placeMarks.first.street}';
    }
    _isLocationChangeLoading = false;
    setState(() {});
  }

  @override
  void dispose() {
    _locationController.dispose();
    // EasyDebounce.cancelAll();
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
                  onCameraIdle: _onCameraIdle,
                  // markers: Set.from({_myLocationMarker}),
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
                          tr('get_location'),
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(
                                  fontSize:
                                      Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
                                  fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    20.ph,
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: GooglePlaceAutoCompleteTextField(
                        textEditingController: _locationController,
                        boxDecoration: const BoxDecoration(border: null),
                        googleAPIKey: mapKey,
                        inputDecoration: InputDecoration(
                          filled: true,
                          fillColor: Theme.of(context).scaffoldBackgroundColor,
                          hintText: tr('search_text'),
                          prefixIcon: Padding(
                            padding: const EdgeInsets.all(12),
                            child: SvgPicture.asset('search_circle'.toSvg),
                          ),
                        ),
                        debounceTime: 800,
                        countries: const ["sa", "eg"],
                        isLatLngRequired: true,
                        getPlaceDetailWithLatLng: (Prediction prediction) {
                          _getLocation(
                              searchedLocation: LatLng(
                                  double.parse(prediction.lat!),
                                  double.parse(prediction.lng!)));
                        },
                        itemClick: (Prediction prediction) {
                          _locationController.text = prediction.description!;
                          _locationController.selection =
                              TextSelection.fromPosition(TextPosition(
                                  offset: prediction.description!.length));
                        },
                        itemBuilder: (context, index, Prediction prediction) {
                          return Container(
                            padding: const EdgeInsets.all(10),
                            child: Row(
                              children: [
                                SvgPicture.asset('location_icon'.toSvg),
                                7.pw,
                                Expanded(
                                    child: Text(prediction.description ?? ""))
                              ],
                            ),
                          );
                        },
                        seperatedBuilder: const Divider(),
                        isCrossBtnShown: true,
                      ),
                    ),
                    // Padding(
                    //   padding: const EdgeInsets.symmetric(horizontal: 16),
                    //   child: InputFormField(
                    //     readOnly: _isLoading,
                    //     hintText: tr('search_text'),
                    //     borderRadius: BorderRadius.circular(40),
                    //     suffixIcon: SvgPicture.asset('search_circle'.toSvg),
                    //     onChanged: (search) {
                    //       _search = search;
                    //       setState(() {});
                    //     },
                    //   ),
                    // ),
                  ],
                ),
                if (_isLocationChangeLoading)
                  Expanded(
                    child: Center(
                      child: Platform.isAndroid
                          ? const CircularProgressIndicator()
                          : const CupertinoActivityIndicator(),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: Theme.of(context).cardColor,
                          ),
                          // child: InkWell(
                          //   onTap: _getLocation,
                          //   child: SvgPicture.asset('active_location'.toSvg),
                          // ),
                          child: Row(
                            children: [
                              InkWell(
                                onTap: _getLocation,
                                child:
                                    SvgPicture.asset('active_location'.toSvg),
                              ),
                              14.pw,
                              Expanded(
                                child: _selectedLocation == null && !_isLoading
                                    ? Text(
                                        tr('location_validation'),
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelLarge
                                            ?.copyWith(
                                                fontSize: Dimensions
                                                    .FONT_SIZE_EXTRA_LARGE,
                                                fontWeight: FontWeight.w700),
                                        textAlign: TextAlign.center,
                                      )
                                    : Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _subLocality ?? '',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyLarge
                                                ?.copyWith(
                                                    fontSize: Dimensions
                                                        .FONT_SIZE_DEFAULT,
                                                    fontWeight:
                                                        FontWeight.w700),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          5.ph,
                                          Text(
                                            _location ?? '',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                    fontSize: Dimensions
                                                        .FONT_SIZE_SMALL,
                                                    fontWeight:
                                                        FontWeight.w400),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                              ),
                            ],
                          ),
                        ),
                        16.ph,
                        CustomButton(
                          onTap: () =>
                              Navigator.pop(context, _selectedLocation),
                          title: tr('confirm'),
                        ),
                        32.ph,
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
