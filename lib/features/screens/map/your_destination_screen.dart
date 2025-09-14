import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:jai/core/const.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/cubit/branches/branches_cubit.dart';
import 'package:jai/cubit/branches/branches_states.dart';
import 'package:jai/cubit/favorite_locations/favorite_locations_cubit.dart';
import 'package:jai/cubit/favorite_locations/favorite_locations_states.dart';
import 'package:jai/cubit/location/location_cubit.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/screens/map/map_screen.dart';
import 'package:jai/features/screens/map/on_my_way_map_screen.dart';
import 'package:jai/features/widgets/bottom_sheets/add_favorite_location_bottom_sheet.dart';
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
    _getData();
  }

  _getData() async {
    await _getLocation(
        searchedLocation: context.read<LocationCubit>().selectedLocation,
        isStart: true);

    FavoriteLocationsCubit.get(context).getFavLocations();
  }

  _submit() {
    if (isBlank(_fromController.text) || isBlank(_toController.text)) {
      showCustomSnackBar(tr('select_locations'), context);
      return;
    }
    FocusScope.of(context).unfocus();
    BranchesCubit.get(context)
        .getBranches(isMap: true, location: _startLocation);
  }

  Future<void> _getLocation(
      {LatLng? searchedLocation, bool isStart = false}) async {
    try {
      _isLoading = true;
      setState(() {});

      if (searchedLocation != null) {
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
            locationSettings:
                const LocationSettings(accuracy: LocationAccuracy.high),
          );
          if (isStart) {
            _startLocation = LatLng(position.latitude, position.longitude);
          } else {
            _endLocation = LatLng(position.latitude, position.longitude);
          }
        }
      }
      if (!context.mounted) return;

      _location = await Utils.getLocationName(
          (isStart ? _startLocation : _endLocation)?.latitude ?? 29.9728896,
          (isStart ? _startLocation : _endLocation)?.longitude ?? 31.2377344);

      if (isStart) {
        _fromController.text = _location ?? '';
      } else {
        _toController.text = _location ?? '';
      }
      _isLoading = false;
      setState(() {});
    } catch (e) {
      _isLoading = false;
      if (context.mounted) setState(() {});
    }
  }

  @override
  void deactivate() {
    FocusScope.of(context).unfocus();
    super.deactivate();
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

      body: BlocConsumer<BranchesCubit, BranchesStates>(
        listener: (context, state) {
          if (state is GetBranchesErrorState) {
            showCustomSnackBar(state.message, context,
                isError: true, isToast: true);
            if (state.statusCode == 401) {
              Navigator.pushAndRemoveUntil(
                  context,
                  CupertinoPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false);
            }
          } else if (state is GetBranchesSuccessState) {
            Navigator.push(
                context,
                CupertinoPageRoute(
                  builder: (_) => OnMyWayMapScreen(
                      startLocation: _startLocation!,
                      endLocation: _endLocation ?? _startLocation!),
                ));
          }
        },
        builder: (context, state) {
          return BlocConsumer<FavoriteLocationsCubit, FavoriteLocationsStates>(
            listener: (context, state) {
              if (state is GetFavLocationErrorState) {
                showCustomSnackBar(state.message, context, isError: true);
                if (state.statusCode == 401) {
                  Navigator.pushAndRemoveUntil(
                      context,
                      CupertinoPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false);
                }
              }
            },
            builder: (context, state) {
              final FavoriteLocationsCubit cubit =
                  FavoriteLocationsCubit.get(context);
              if (state is GetFavLocationLoadingState || _isLoading) {
                return const AppProgressBar();
              }
              return LayoutBuilder(
                builder: (context, constraints) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SafeArea(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    const Back(),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            tr('your_destination'),
                                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                                  fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                          Text(
                                            tr('your_destination_desc'),
                                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                        const SizedBox(height: 20),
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
                                      fillColor:
                                          ColorsManager.scaffoldBackgroundColor,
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
                                                                AddfavoriteLocationBottomSheet(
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
                                                    key:
                                                        const ValueKey('icon1'),
                                                    fit: BoxFit.cover,
                                                  )
                                                : SvgPicture.asset(
                                                    'fav_location'.toSvg,
                                                    key:
                                                        const ValueKey('icon2'),
                                                  ),
                                          ),
                                        ),
                                      ),
                                      disabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            color: Theme.of(context)
                                                .primaryColor
                                                .withValues(alpha: 0.4)),
                                        borderRadius: BorderRadius.circular(40),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            color: Theme.of(context)
                                                .primaryColor
                                                .withValues(alpha: 0.4)),
                                        borderRadius: BorderRadius.circular(40),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            color: Theme.of(context)
                                                .primaryColor
                                                .withValues(alpha: 0.4)),
                                        borderRadius: BorderRadius.circular(40),
                                      ),
                                      border: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            color: Theme.of(context)
                                                .primaryColor
                                                .withValues(alpha: 0.4)),
                                        borderRadius: BorderRadius.circular(40),
                                      ),
                                    ),
                                    debounceTime: 800,
                                    countries: const ['sa', 'eg'],
                                    isLatLngRequired: true,
                                    getPlaceDetailWithLatLng:
                                        (Prediction prediction) {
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
                                          TextSelection.fromPosition(
                                              TextPosition(
                                                  offset: prediction
                                                      .description!.length));
                                    },
                                    itemBuilder: (context, index,
                                        Prediction prediction) {
                                      return _fromController.text.isNotEmpty
                                          ? Container(
                                              padding: const EdgeInsets.all(10),
                                              child: Row(
                                                children: [
                                                  SvgPicture.asset(
                                                      'location_icon'.toSvg),
                                                  const SizedBox(width: 7),
                                                  Expanded(
                                                      child: Text(prediction
                                                              .description ??
                                                          ""))
                                                ],
                                              ),
                                            )
                                          : const SizedBox.shrink();
                                    },
                                    seperatedBuilder: const Divider(),
                                    isCrossBtnShown: false,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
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
                                      fillColor:
                                          ColorsManager.scaffoldBackgroundColor,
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
                                        onTap: isBlank(_toController.text)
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
                                                                AddfavoriteLocationBottomSheet(
                                                              name:
                                                                  _toController
                                                                      .text,
                                                              lat: _endLocation
                                                                      ?.latitude
                                                                      .toString() ??
                                                                  '0',
                                                              long: _endLocation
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
                                                    key:
                                                        const ValueKey('icon1'),
                                                    fit: BoxFit.cover,
                                                  )
                                                : SvgPicture.asset(
                                                    'fav_location'.toSvg,
                                                    key:
                                                        const ValueKey('icon2'),
                                                  ),
                                          ),
                                        ),
                                      ),
                                      disabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            color: Theme.of(context)
                                                .primaryColor
                                                .withValues(alpha: 0.4)),
                                        borderRadius: BorderRadius.circular(40),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            color: Theme.of(context)
                                                .primaryColor
                                                .withValues(alpha: 0.4)),
                                        borderRadius: BorderRadius.circular(40),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            color: Theme.of(context)
                                                .primaryColor
                                                .withValues(alpha: 0.4)),
                                        borderRadius: BorderRadius.circular(40),
                                      ),
                                      border: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            color: Theme.of(context)
                                                .primaryColor
                                                .withValues(alpha: 0.4)),
                                        borderRadius: BorderRadius.circular(40),
                                      ),
                                    ),
                                    debounceTime: 800,
                                    countries: const ['sa', 'eg'],
                                    isLatLngRequired: true,
                                    getPlaceDetailWithLatLng:
                                        (Prediction prediction) {
                                      if (_toController.text.isNotEmpty) {
                                        _getLocation(
                                            searchedLocation: LatLng(
                                                double.parse(prediction.lat!),
                                                double.parse(prediction.lng!)));
                                      }
                                    },
                                    itemClick: (Prediction prediction) {
                                      _toController.text =
                                          prediction.description!;
                                      _toController.selection =
                                          TextSelection.fromPosition(
                                              TextPosition(
                                                  offset: prediction
                                                      .description!.length));
                                    },
                                    itemBuilder: (context, index,
                                        Prediction prediction) {
                                      return _toController.text.isNotEmpty
                                          ? Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 12),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  SvgPicture.asset(
                                                      'location_icon'.toSvg),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                      child: Text(
                                                          style: Theme.of(
                                                                  context)
                                                              .textTheme
                                                              .labelLarge
                                                              ?.copyWith(
                                                                  fontSize:
                                                                      Dimensions
                                                                          .FONT_SIZE_DEFAULT,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w400),
                                                          prediction
                                                                  .description ??
                                                              ""))
                                                ],
                                              ),
                                            )
                                          : const SizedBox.shrink();
                                    },
                                    seperatedBuilder: const SizedBox(height: 2),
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
                                              final searchedLocation =
                                                  await Navigator.push(
                                                      context,
                                                      CupertinoPageRoute(
                                                          builder: (_) =>
                                                              const MapScreen()));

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
                                                const SizedBox(width: 10),
                                                Text(
                                                  tr('select_location_map'),
                                                  style: TextStyle(
                                                      color: ColorsManager
                                                          .primaryTeal,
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
                                          await _getLocation(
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
                                        title: tr('current_location'),
                                        assetPath: 'current_location'.toSvg,
                                      ),
                                      if (cubit.favoriteLocations?.isNotEmpty ??
                                          false)
                                        LocationCard(
                                          title: tr('favorites'),
                                          assetPath: 'fav_locations'.toSvg,
                                        ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 24),
                                        child: Column(
                                          children: cubit.favoriteLocations
                                                  ?.map(
                                                    (favLocation) =>
                                                        LocationCard(
                                                      onTap: () async {
                                                        await _getLocation(
                                                            isStart: _fromFocus,
                                                            searchedLocation: LatLng(
                                                                double.parse(
                                                                    favLocation
                                                                            .addressLat ??
                                                                        '0'),
                                                                double.parse(
                                                                    favLocation
                                                                            .addressLong ??
                                                                        '0')));

                                                        if (_fromFocus) {
                                                          _fromController.text =
                                                              favLocation
                                                                      .name ??
                                                                  '';
                                                        }
                                                        if (_toFocus) {
                                                          _toController.text =
                                                              favLocation
                                                                      .name ??
                                                                  '';
                                                        }
                                                        _fromFocus = false;
                                                        _toFocus = false;
                                                        setState(() {});
                                                      },
                                                      title: favLocation.name ??
                                                          '',
                                                      assetPath:
                                                          'location_icon'.toSvg,
                                                      canFav: true,
                                                      onDeleteLocation:
                                                          () async {
                                                        final FavoriteLocationsCubit
                                                            cubit =
                                                            FavoriteLocationsCubit
                                                                .get(context);

                                                        cubit.deleteFavLocation(
                                                            favLocation.id!);
                                                      },
                                                      isLast: favLocation.id ==
                                                          cubit
                                                              .favoriteLocations
                                                              ?.last
                                                              .id,
                                                    ),
                                                  )
                                                  .toList() ??
                                              [],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              },
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                        const Spacer(),
                        CustomButton(
                          onTap: _submit,
                          title: tr('confirm'),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}


