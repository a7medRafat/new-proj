import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_dynamic_links/firebase_dynamic_links.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/user_model.dart';
import 'package:logger/logger.dart';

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

  final _api = DioHelper.instance;
  final logger = Logger();
  updateLocation(LatLng newLocation) async {
    selectedLocation = newLocation;
    // تحديث الواجهة الأمامية
    emit(EditLocationSuccessdState(newLocation));
    // إرسال الموقع الجديد إلى الـ Backend
    await sendLocationToBackend(newLocation);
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

    // debugPrint('Short link: ${shortLink.shortUrl}');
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

  Future<void> sendLocationToBackend(LatLng newLocation) async {
    emit(EditLocationLoadingState());
    final token = await UserModel.getToken;
    final data = {
      'address_lat': newLocation.latitude,
      'address_long': newLocation.longitude,
    };
    await _api.postData(ApiNames.updateLocation, body: data,token:token ).then((value) async {
      final data = value.data;
      if (value.statusCode == 200 && data['status']) {
        emit(EditLocationSuccessdState(newLocation));
      }else if (value.statusCode == 401) {
        UserModel.removeUserData();
        emit(EditLocationErrorState(data['message'], statusCode: value.statusCode));
      }
       else if (value.statusCode == 404) {
        emit(EditLocationErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(EditLocationErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(EditLocationErrorState('${data['message']}'));
        } else {
          emit(EditLocationErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      logger.e(e.toString());
      logger.e(s.toString());
      emit(EditLocationErrorState(e.toString()));
    });
  }

}

