import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

class DioClient {
  //Singleton
  DioClient._() {
    // Attach Logger
    if (kDebugMode) _dio.interceptors.add(_logger);
  }

  static final DioClient instance = DioClient._();

  // Http Client
  final Dio _dio = Dio();

  // Logger
  final PrettyDioLogger _logger = PrettyDioLogger(
    requestBody: true,
    responseBody: true,
    requestHeader: true,
    error: true,
  );

  // Headers
  final Map<String, dynamic> _apiHeaders = <String, dynamic>{
    'Accept': 'application/json',
  };

  ////////////////////////////// END POINTS ///////////////////////////////////
  static const String _registerEndPoint = "register";
  static const String _loginEndPoint = "login";
  ////////////////////////////// METHODS //////////////////////////////////////

  ///////////////////////////////// UTILS /////////////////////////////////////
  // Getting User Token.
  // Future<String?> _getUserToken() async => await UserModel.getToken;
}
