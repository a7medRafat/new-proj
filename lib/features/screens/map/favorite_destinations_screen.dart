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
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/cubit/favorite_locations/favorite_locations_cubit.dart';
import 'package:jai/cubit/favorite_locations/favorite_locations_states.dart';
import 'package:jai/cubit/location/location_cubit.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/screens/map/map_screen.dart';
import 'package:jai/features/widgets/bottom_sheets/add_favorite_location_bottom_sheet.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/cards/map/location_card.dart';
import 'package:jai/features/widgets/custom_packages/animations/custom_animated_switcher.dart';
import 'package:jai/features/widgets/custom_packages/animations/tween_animation.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';
import 'package:quiver/strings.dart';

class favoriteDestinationsScreen extends StatefulWidget {
  const favoriteDestinationsScreen({super.key});

  @override
  State<favoriteDestinationsScreen> createState() =>
      _favoriteDestinationsScreenState();
}

class _favoriteDestinationsScreenState
    extends State<favoriteDestinationsScreen> {
  final TextEditingController _fromController = TextEditingController();
  bool _fromFocus = false;
  bool _fromFav = false;
  String? _location;
  bool _isLoading = true;
  LatLng? _startLocation;

  @override
  void initState() {
    super.initState();
    _getLocation(
        searchedLocation: context.read<LocationCubit>().selectedLocation);
    _getData();
  }

  Future<void> _getLocation({LatLng? searchedLocation}) async {
    try {
      _isLoading = true;
      setState(() {});
      if (searchedLocation != null) {
        await Future.delayed(const Duration(milliseconds: 300));
        _startLocation = searchedLocation;
        if (!mounted) return;
        final placeMarks = await placemarkFromCoordinates(
          _startLocation?.latitude ?? 29.9728896,
          _startLocation?.longitude ?? 31.2377344,
        );
        final placemark = placeMarks.first;
        _location = [
          placemark.subLocality,
          placemark.street?.contains('+') ?? true ? '' : placemark.street,
          placemark.locality,
          placemark.administrativeArea,
          placemark.country,
        ].where((element) => element != null && element.isNotEmpty).join(', ');

        _fromController.text = _location ?? '';
      } else {
        LocationPermission permission = await Geolocator.requestPermission();

        if (permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always) {
          Position position = await Geolocator.getCurrentPosition(
              desiredAccuracy: LocationAccuracy.high);
          _startLocation = LatLng(position.latitude, position.longitude);
        }

        if (!mounted) return;
        final placeMarks = await placemarkFromCoordinates(
          _startLocation?.latitude ?? 29.9728896,
          _startLocation?.longitude ?? 31.2377344,
        );
        _location =
            '${isBlank(placeMarks.first.subLocality) ? '' : '${placeMarks.first.subLocality},'} ${placeMarks.first.street}';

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

  _getData() {
    favoriteLocationsCubit.get(context).getFavLocations();
  }

  @override
  void dispose() {
    _fromController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: Text(
          tr('your_location'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
              fontWeight: FontWeight.w700),
        ),
        leading: const Back(),
        elevation: 0,
      ),
      body: BlocConsumer<favoriteLocationsCubit, favoriteLocationsStates>(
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
          final favoriteLocationsCubit cubit =
              favoriteLocationsCubit.get(context);
          if (state is GetFavLocationLoadingState || _isLoading) {
            return const AppProgressBar();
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
                                onFocusChange: (focus) =>
                                    setState(() => _fromFocus = focus),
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
                                    _getLocation(
                                        searchedLocation: LatLng(
                                            double.parse(prediction.lat!),
                                            double.parse(prediction.lng!)));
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
                                          const SizedBox(width: 7),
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
                            TweenAnimation(
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      TextButton(
                                        onPressed: () async {
                                          final searchedLocation =
                                              await Navigator.push(
                                                  context,
                                                  CupertinoPageRoute(
                                                      builder: (_) =>
                                                          const MapScreen(
                                                            fromHome: false,
                                                          )));

                                          await _getLocation(
                                              searchedLocation:
                                                  searchedLocation);

                                          setState(() {});
                                        },
                                        child: Row(
                                          children: [
                                            SvgPicture.asset(
                                                'location_tap'.toSvg),
                                            const SizedBox(width: 10),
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
                                      await _getLocation();
                                      _fromController.text = _location ?? '';
                                      setState(() {});
                                    },
                                    title: tr('current_location'),
                                    assetPath: 'current_location'.toSvg,
                                    isLast: cubit.favoriteLocations?.isEmpty ??
                                        true,
                                  ),
                                  if (cubit.favoriteLocations?.isNotEmpty ??
                                      false)
                                    LocationCard(
                                      title: tr('favorites'),
                                      assetPath: 'fav_locations'.toSvg,
                                    ),
                                  ...cubit.favoriteLocations
                                          ?.map(
                                            (favLocation) => LocationCard(
                                              onTap: () {
                                                _getLocation(
                                                    searchedLocation: LatLng(
                                                        double.parse(favLocation
                                                                .addressLat ??
                                                            '0'),
                                                        double.parse(favLocation
                                                                .addressLong ??
                                                            '0')));
                                                _fromController.text =
                                                    favLocation.name ?? '';
                                                setState(() {});
                                              },
                                              title: favLocation.name ?? '',
                                              assetPath: 'location_icon'.toSvg,
                                              canFav: true,
                                              onDeleteLocation: () async {
                                                final favoriteLocationsCubit
                                                    cubit =
                                                    favoriteLocationsCubit
                                                        .get(context);

                                                cubit.deleteFavLocation(
                                                    favLocation.id!);
                                              },
                                              isLast: favLocation.id ==
                                                  cubit.favoriteLocations?.last
                                                      .id,
                                            ),
                                          )
                                          .toList() ??
                                      [],
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                        CustomButton(
                          onTap: () async {
                            if (isBlank(_fromController.text)) {
                              showCustomSnackBar(
                                  tr('select_location'), context);
                              return;
                            }
                            Navigator.pop(context, _startLocation);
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
