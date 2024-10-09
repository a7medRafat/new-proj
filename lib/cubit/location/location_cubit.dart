import 'package:firebase_dynamic_links/firebase_dynamic_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

// import '../../res/res_api_names.dart';
import 'location_states.dart';

class LocationCubit extends Cubit<LocationStates> {
  LocationCubit() : super(LocationInitState());

  static LocationCubit get(context) => BlocProvider.of(context);

  String? subLocality;
  String? location;
  LatLng? selectedLocation;
  LatLng? startLocation;
  LatLng? endLocation;

  updateLocation(LatLng newLocation) {
    selectedLocation = newLocation;
    emit(state);
  }

  Future<String> getShortMapLink(String link) async {
    final DynamicLinkParameters parameters = DynamicLinkParameters(
      uriPrefix: 'https://kabret.page.link',
      link: Uri.parse(link),
      androidParameters: AndroidParameters(
        packageName: 'com.google.maps',
        fallbackUrl: Uri.parse(link),
      ),
      iosParameters: IOSParameters(
        bundleId: 'com.google.maps',
        fallbackUrl: Uri.parse(link),
      ),
    );

    final ShortDynamicLink shortLink =
        await FirebaseDynamicLinks.instance.buildShortLink(parameters);

    return shortLink.shortUrl.toString();
    // final Uri shortUrl = shortLink.shortUrl;
    // debugPrint('Short link: $shortUrl');
    //
    // final Uri dynamicUrl = await parameters.buildShortLink();
    // final ShortDynamicLink shortLink = await DynamicLinkParameters.shortenUrl(
    //   dynamicUrl,
    //   DynamicLinkParametersOptions(
    //     shortDynamicLinkPathLength: ShortDynamicLinkPathLength.short,
    //   ),
    // );

    debugPrint('Short link: ${shortLink.shortUrl}');
    // emit(GetShortLinkLoadingState());
    // final api = MapDioHelper.instance;
    //
    // await api.postData(link).then((value) async {
    //   final data = value.data;
    //
    //   if (value.statusCode == 200 && data['status']) {
    //     emit(GetShortLinkSuccessState());
    //     return data['link'];
    //   } else if (value.statusCode == 404) {
    //     emit(GetShortLinkErrorState());
    //     return link;
    //   } else if (value.statusCode == 442) {
    //     emit(GetShortLinkErrorState());
    //     return link;
    //   } else {
    //     if (data['message'] != null) {
    //       emit(GetShortLinkErrorState());
    //     } else {
    //       emit(GetShortLinkErrorState());
    //     }
    //     return link;
    //   }
    // }).catchError((e, s) {
    //   debugPrint(e.toString());
    //   debugPrint(s.toString());
    //   emit(GetShortLinkErrorState());
    //   return link;
    // });
    // return link;
  }
}
