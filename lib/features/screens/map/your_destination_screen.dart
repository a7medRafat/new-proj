import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:jai/core/const.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/branches/branches_cubit.dart';
import 'package:jai/cubit/favourite_locations/favourite_locations_cubit.dart';
import 'package:jai/cubit/favourite_locations/favourite_locations_states.dart';
import 'package:jai/cubit/location/location_cubit.dart';
import 'package:jai/features/screens/map/map_screen.dart';
import 'package:jai/features/screens/map/on_my_way_map_screen.dart';
import 'package:jai/features/widgets/bottom_sheets/add_favourite_location_bottom_sheet.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/cards/map/location_card.dart';
import 'package:jai/features/widgets/custom_packages/animations/custom_animated_switcher.dart';
import 'package:jai/features/widgets/custom_packages/animations/tween_animation.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';
import 'package:quiver/strings.dart';

class YourDestinationScreen extends StatefulWidget {
  const YourDestinationScreen({super.key});

  @override
  State<YourDestinationScreen> createState() => _YourDestinationScreenState();
}

class _YourDestinationScreenState extends State<YourDestinationScreen> {
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  bool _fromFocus = false;
  bool _toFocus = false;
  bool _fromFav = false;
  bool _toFav = false;
  String? _location;
  bool _isLoading = true;
  LatLng? _startLocation;
  LatLng? _endLocation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      _getLocation(
          searchedLocation: context.read<LocationCubit>().selectedLocation,
          isStart: true);
      _getData();
    });
  }

  _getData() async {
    final BranchesCubit cubit = BranchesCubit.get(context);
    final FavouriteLocationsCubit locationsCubit =
        FavouriteLocationsCubit.get(context);

    cubit.getBranches(isMap: true);
    locationsCubit.getFavLocations();
  }

  Future<void> _getLocation(
      {LatLng? searchedLocation, bool isStart = false}) async {
    try {
      _isLoading = true;
      setState(() {});
      if (searchedLocation != null) {
        await Future.delayed(const Duration(milliseconds: 300));
        if (isStart) {
          _startLocation = searchedLocation;
        } else {
          _endLocation = searchedLocation;
        }
      } else {
        LocationPermission permission = await Geolocator.requestPermission();

        if (permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always) {
          Position position = await Geolocator.getCurrentPosition(
              desiredAccuracy: LocationAccuracy.high);
          if (isStart) {
            _startLocation = LatLng(position.latitude, position.longitude);
          } else {
            _endLocation = LatLng(position.latitude, position.longitude);
          }
        }
      }
      if (!mounted) return;
      final placeMarks = await placemarkFromCoordinates(
        (isStart ? _startLocation : _endLocation)?.latitude ?? 29.9728896,
        (isStart ? _startLocation : _endLocation)?.longitude ?? 31.2377344,
        localeIdentifier: context.locale.languageCode,
      );
      _location =
          '${isBlank(placeMarks.first.subLocality) ? '' : '${placeMarks.first.subLocality},'} ${placeMarks.first.street}';
      if (isStart) {
        _fromController.text = _location ?? '';
      }
      _isLoading = false;
      if (mounted) {
        setState(() {});
      } else {
        _isLoading = false;
        if (mounted) setState(() {});
      }
    } catch (e) {
      _isLoading = false;
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('your_destination'),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
                  fontWeight: FontWeight.w700),
            ),
            Text(
              tr('your_destination_desc'),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                  fontWeight: FontWeight.w700),
            ),
          ],
        ),
        leading: const Back(),
        elevation: 0,
      ),
      body: BlocConsumer<FavouriteLocationsCubit, FavouriteLocationsStates>(
        listener: (context, state) {
          if (state is GetFavLocationErrorState) {
            showCustomSnackBar(state.error, context, isError: true);
          }
        },
        builder: (context, state) {
          final FavouriteLocationsCubit cubit =
              FavouriteLocationsCubit.get(context);
          if (state is GetFavLocationLoadingState || _isLoading) {
            return Center(
              child: Platform.isAndroid
                  ? const CircularProgressIndicator()
                  : const CupertinoActivityIndicator(),
            );
          }
          return LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                      minWidth: constraints.maxWidth,
                      minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 20, horizontal: 16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FocusScope(
                              child: Focus(
                                onFocusChange: (focus) => setState(() {
                                  _fromFocus = focus;
                                }),
                                child: GooglePlaceAutoCompleteTextField(
                                  textEditingController: _fromController,
                                  boxDecoration:
                                      const BoxDecoration(border: null),
                                  googleAPIKey: mapKey,
                                  inputDecoration: InputDecoration(
                                    filled: true,
                                    fillColor: Theme.of(context)
                                        .scaffoldBackgroundColor,
                                    hintText: tr('starting_point'),
                                    prefixIcon: Padding(
                                      padding: const EdgeInsets.all(24),
                                      child: SvgPicture.asset(
                                        'green_dot'.toSvg,
                                        height: 6,
                                        width: 6,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    suffixIcon: InkWell(
                                      onTap: isBlank(_fromController.text)
                                          ? null
                                          : () async {
                                              bool fav = _fromFav;
                                              if (!fav) {
                                                fav =
                                                    await showModalBottomSheet(
                                                          context: context,
                                                          backgroundColor:
                                                              Colors
                                                                  .transparent,
                                                          isScrollControlled:
                                                              true,
                                                          useSafeArea: true,
                                                          builder: (builder) =>
                                                              AddFavouriteLocationBottomSheet(
                                                            name:
                                                                _fromController
                                                                    .text,
                                                            lat: _startLocation
                                                                    ?.latitude
                                                                    .toString() ??
                                                                '0',
                                                            long: _startLocation
                                                                    ?.longitude
                                                                    .toString() ??
                                                                '0',
                                                          ),
                                                        ) ??
                                                        false;
                                              }
                                              _fromFav = fav;
                                              setState(() {});
                                            },
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: CustomAnimatedSwitcher(
                                          asset: _fromFav
                                              ? SvgPicture.asset(
                                                  'fav_location_filled'.toSvg,
                                                  height: 16,
                                                  width: 16,
                                                  key: const ValueKey('icon1'),
                                                  fit: BoxFit.cover,
                                                )
                                              : SvgPicture.asset(
                                                  'fav_location'.toSvg,
                                                  key: const ValueKey('icon2'),
                                                ),
                                        ),
                                      ),
                                    ),
                                    disabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                          color: Theme.of(context)
                                              .primaryColor
                                              .withOpacity(0.4)),
                                      borderRadius: BorderRadius.circular(40),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                          color: Theme.of(context)
                                              .primaryColor
                                              .withOpacity(0.4)),
                                      borderRadius: BorderRadius.circular(40),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                          color: Theme.of(context)
                                              .primaryColor
                                              .withOpacity(0.4)),
                                      borderRadius: BorderRadius.circular(40),
                                    ),
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide(
                                          color: Theme.of(context)
                                              .primaryColor
                                              .withOpacity(0.4)),
                                      borderRadius: BorderRadius.circular(40),
                                    ),
                                  ),
                                  debounceTime: 800,
                                  countries: const ['sa', 'eg'],
                                  isLatLngRequired: true,
                                  getPlaceDetailWithLatLng:
                                      (Prediction prediction) {
                                    // _startLocation = LatLng(
                                    //     double.parse(prediction.lat!),
                                    //     double.parse(prediction.lng!));
                                    // setState(() {});
                                    _getLocation(
                                        searchedLocation: LatLng(
                                            double.parse(prediction.lat!),
                                            double.parse(prediction.lng!)),
                                        isStart: true);
                                  },
                                  itemClick: (Prediction prediction) {
                                    _fromController.text =
                                        prediction.description!;
                                    _fromController.selection =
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
                                          7.pw,
                                          Expanded(
                                              child: Text(
                                                  prediction.description ?? ""))
                                        ],
                                      ),
                                    );
                                  },
                                  seperatedBuilder: const Divider(),
                                  isCrossBtnShown: false,
                                ),
                              ),
                            ),
                            FocusScope(
                              child: Focus(
                                onFocusChange: (focus) => setState(() {
                                  _toFocus = focus;
                                }),
                                child: GooglePlaceAutoCompleteTextField(
                                  textEditingController: _toController,
                                  boxDecoration:
                                      const BoxDecoration(border: null),
                                  googleAPIKey: mapKey,
                                  inputDecoration: InputDecoration(
                                    filled: true,
                                    fillColor: Theme.of(context)
                                        .scaffoldBackgroundColor,
                                    hintText: tr('arrival_point'),
                                    prefixIcon: Padding(
                                      padding: const EdgeInsets.all(24),
                                      child: SvgPicture.asset(
                                        'red_dot'.toSvg,
                                        height: 6,
                                        width: 6,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    suffixIcon: InkWell(
                                      onTap: isBlank(_fromController.text)
                                          ? null
                                          : () async {
                                              bool fav = _toFav;
                                              if (!fav) {
                                                fav =
                                                    await showModalBottomSheet(
                                                          context: context,
                                                          backgroundColor:
                                                              Colors
                                                                  .transparent,
                                                          isScrollControlled:
                                                              true,
                                                          useSafeArea: true,
                                                          builder: (builder) =>
                                                              AddFavouriteLocationBottomSheet(
                                                            name:
                                                                _fromController
                                                                    .text,
                                                            lat: _startLocation
                                                                    ?.latitude
                                                                    .toString() ??
                                                                '0',
                                                            long: _startLocation
                                                                    ?.longitude
                                                                    .toString() ??
                                                                '0',
                                                          ),
                                                        ) ??
                                                        false;
                                              }
                                              _toFav = fav;
                                              setState(() {});
                                            },
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: CustomAnimatedSwitcher(
                                          asset: _toFav
                                              ? SvgPicture.asset(
                                                  'fav_location_filled'.toSvg,
                                                  height: 16,
                                                  width: 16,
                                                  key: const ValueKey('icon1'),
                                                  fit: BoxFit.cover,
                                                )
                                              : SvgPicture.asset(
                                                  'fav_location'.toSvg,
                                                  key: const ValueKey('icon2'),
                                                ),
                                        ),
                                      ),
                                    ),
                                    disabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                          color: Theme.of(context)
                                              .primaryColor
                                              .withOpacity(0.4)),
                                      borderRadius: BorderRadius.circular(40),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                          color: Theme.of(context)
                                              .primaryColor
                                              .withOpacity(0.4)),
                                      borderRadius: BorderRadius.circular(40),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                          color: Theme.of(context)
                                              .primaryColor
                                              .withOpacity(0.4)),
                                      borderRadius: BorderRadius.circular(40),
                                    ),
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide(
                                          color: Theme.of(context)
                                              .primaryColor
                                              .withOpacity(0.4)),
                                      borderRadius: BorderRadius.circular(40),
                                    ),
                                  ),
                                  debounceTime: 800,
                                  countries: const ['sa', 'eg'],
                                  isLatLngRequired: true,
                                  getPlaceDetailWithLatLng:
                                      (Prediction prediction) {
                                    // _endLocation = LatLng(
                                    //     double.parse(prediction.lat!),
                                    //     double.parse(prediction.lng!));
                                    // setState(() {});

                                    _getLocation(
                                        searchedLocation: LatLng(
                                            double.parse(prediction.lat!),
                                            double.parse(prediction.lng!)));
                                  },
                                  itemClick: (Prediction prediction) {
                                    _toController.text =
                                        prediction.description!;
                                    _toController.selection =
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
                                          7.pw,
                                          Expanded(
                                              child: Text(
                                                  prediction.description ?? ""))
                                        ],
                                      ),
                                    );
                                  },
                                  seperatedBuilder: const Divider(),
                                  isCrossBtnShown: false,
                                ),
                              ),
                            ),
                            if (_fromFocus || _toFocus) ...{
                              TweenAnimation(
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        TextButton(
                                          onPressed: () async {
                                            final tmpFocus = _fromFocus
                                                ? 'from'
                                                : _toFocus
                                                    ? 'to'
                                                    : '';
                                            final searchedLocation =
                                                await Navigator.push(
                                                    context,
                                                    CupertinoPageRoute(
                                                        builder: (_) =>
                                                            const MapScreen()));

                                            _fromFocus = tmpFocus == 'from';
                                            _toFocus = tmpFocus == 'to';

                                            await _getLocation(
                                                searchedLocation:
                                                    searchedLocation,
                                                isStart: _fromFocus);
                                            if (_fromFocus) {
                                              _fromController.text =
                                                  _location ?? '';
                                            }
                                            if (_toFocus) {
                                              _toController.text =
                                                  _location ?? '';
                                            }
                                            setState(() {});
                                          },
                                          child: Row(
                                            children: [
                                              SvgPicture.asset(
                                                  'location_tap'.toSvg),
                                              10.pw,
                                              Text(
                                                tr('select_location_map'),
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                        fontSize: Dimensions
                                                            .FONT_SIZE_LARGE,
                                                        fontWeight:
                                                            FontWeight.w400),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    LocationCard(
                                      onTap: () async {
                                        await _getLocation(isStart: _fromFocus);
                                        if (_fromFocus) {
                                          _fromController.text =
                                              _location ?? '';
                                        }
                                        if (_toFocus) {
                                          _toController.text = _location ?? '';
                                        }
                                        setState(() {});
                                      },
                                      title: tr('current_location'),
                                      assetPath: 'current_location'.toSvg,
                                    ),
                                    if (cubit.favouriteLocations?.isNotEmpty ??
                                        false)
                                      LocationCard(
                                        title: tr('favourites'),
                                        assetPath: 'fav_locations'.toSvg,
                                      ),
                                    ...cubit.favouriteLocations
                                            ?.map(
                                              (favLocation) => LocationCard(
                                                onTap: () {
                                                  _getLocation(
                                                      isStart: _fromFocus,
                                                      searchedLocation: LatLng(
                                                          double.parse(favLocation
                                                                  .addressLat ??
                                                              '0'),
                                                          double.parse(favLocation
                                                                  .addressLong ??
                                                              '0')));
                                                  if (_fromFocus) {
                                                    _fromController.text =
                                                        favLocation.name ?? '';
                                                  }
                                                  if (_toFocus) {
                                                    _toController.text =
                                                        favLocation.name ?? '';
                                                  }
                                                  setState(() {});
                                                },
                                                title: favLocation.name ?? '',
                                                assetPath:
                                                    'location_icon'.toSvg,
                                                canFav: true,
                                                onDeleteLocation: () async {
                                                  final FavouriteLocationsCubit
                                                      cubit =
                                                      FavouriteLocationsCubit
                                                          .get(context);

                                                  cubit.deleteFavLocation(
                                                      favLocation.id!);
                                                },
                                                isLast: favLocation.id ==
                                                    cubit.favouriteLocations
                                                        ?.last.id,
                                              ),
                                            )
                                            .toList() ??
                                        [],
                                    // LocationCard(
                                    //   title: tr('favourites'),
                                    //   assetPath: 'fav_locations'.toSvg,
                                    // ),
                                    // LocationCard(
                                    //   onTap: () {
                                    //     _getLocation(
                                    //         searchedLocation:
                                    //             const LatLng(29.324234, 31.9048329),
                                    //         isStart: _fromFocus);
                                    //     if (_fromFocus) {
                                    //       _fromController.text =
                                    //           'كويزار للتسويق الرقمي';
                                    //     }
                                    //     if (_toFocus) {
                                    //       _toController.text =
                                    //           'كويزار للتسويق الرقمي';
                                    //     }
                                    //     setState(() {});
                                    //   },
                                    //   title: 'كويزار للتسويق الرقمي',
                                    //   assetPath: 'location_icon'.toSvg,
                                    //   canFav: true,
                                    // ),
                                    // LocationCard(
                                    //   onTap: () {
                                    //     _getLocation(
                                    //         searchedLocation:
                                    //             const LatLng(29.324234, 31.9048329),
                                    //         isStart: _fromFocus);
                                    //     if (_fromFocus) {
                                    //       _fromController.text =
                                    //           'النعيم - شارع الأمير سلطان';
                                    //     }
                                    //     if (_toFocus) {
                                    //       _toController.text =
                                    //           'النعيم - شارع الأمير سلطان';
                                    //     }
                                    //     setState(() {});
                                    //   },
                                    //   title: 'النعيم - شارع الأمير سلطان',
                                    //   assetPath: 'location_icon'.toSvg,
                                    //   canFav: true,
                                    //   isLast: true,
                                    // ),
                                  ],
                                ),
                              ),
                            },
                            24.ph,
                          ],
                        ),
                        CustomButton(
                          onTap: () async {
                            if (isBlank(_fromController.text) ||
                                isBlank(_toController.text)) {
                              showCustomSnackBar(
                                  tr('select_locations'), context);
                              return;
                            }
                            // await context.read<ServiceProvider>().getDirections(
                            //     _startLocation!.latitude,
                            //     _startLocation!.longitude,
                            //     _endLocation!.latitude,
                            //     _endLocation!.longitude);
                            await Navigator.push(
                                context,
                                CupertinoPageRoute(
                                  builder: (_) => OnMyWayMapScreen(
                                      startLocation: _startLocation!,
                                      endLocation:
                                          _endLocation ?? _startLocation!),
                                ));
                            _endLocation = null;
                            _toController.text = '';
                            setState(() {});
                          },
                          title: tr('confirm'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
