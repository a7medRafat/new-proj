// import 'package:dio/dio.dart';
// import 'package:flutter/foundation.dart' show kDebugMode;
// import 'package:jai/core/const.dart';
// import 'package:pretty_dio_logger/pretty_dio_logger.dart';
//
// class DioClient {
//   //Singleton
//   DioClient._() {
//     // Attach Logger
//     if (kDebugMode) _dio.interceptors.add(_logger);
//   }
//
//   static final DioClient instance = DioClient._();
//
//   // Http Client
//   final Dio _dio = Dio();
//
//   // Logger
//   final PrettyDioLogger _logger = PrettyDioLogger(
//     requestBody: true,
//     responseBody: true,
//     requestHeader: true,
//     error: true,
//   );
//
//   // Headers
//   final Map<String, dynamic> _apiHeaders = <String, dynamic>{
//     'Accept': 'application/json',
//   };
//
//   ////////////////////////////// END POINTS ///////////////////////////////////
//   ////////////////////////////// METHODS //////////////////////////////////////
//   Future<void> getDirections(
//       double sLat, double sLng, double eLat, double eLng) async {
//     final response = await _dio.get(
//       'https://maps.googleapis.com/maps/api/directions/json?origin=$sLat,$sLng&destination=$eLat,$eLng&key=$mapKey',
//       options: Options(
//         headers: {
//           ..._apiHeaders,
//         },
//       ),
//     );
//
//     if (response.data['code'] == 200 &&
//         response.data['conversations'] != null) {
//       // List<MessageModel> l = <MessageModel>[];
//       // for (var license in (response.data['conversations'])) {
//       //   l.add(MessageModel.fromMap(license));
//       // }
//       return response.data;
//     } else if (response.data['code'] == 404 &&
//         response.data['conversations'] == null) {
//       // List<MessageModel> l = <MessageModel>[];
//       return response.data;
//     } else {
//       throw response.data;
//     }
//   }
// }
