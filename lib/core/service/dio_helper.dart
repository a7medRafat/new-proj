import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:jai/res/res_api_names.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

class DioHelper {
  static final instance = DioHelper._();

  static Dio dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      headers: {
        'Content-Type': 'application/json',
      },
      receiveDataWhenStatusError: true,
    ),
  );

  //Singleton
  DioHelper._() {
    // Attach Logger
    if (kDebugMode) dio.interceptors.add(_logger);
  }

  // Logger
  static final PrettyDioLogger _logger = PrettyDioLogger(
    requestBody: true,
    responseBody: true,
    requestHeader: true,
    error: true,
  );

  static init() {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        headers: {
          'Content-Type': 'application/json',
        },
        receiveDataWhenStatusError: true,
      ),
    );
  }

  Future<Response> getData(String url,
          {Map<String, dynamic>? query, String? token}) async =>
      await dio.get(
        url,
        queryParameters: query,
        options: Options(
          headers: {
            if (token != null) 'Authorization': 'Bearer $token',
          },
        ),
      );

  Future<Response> postData(
    String url, {
    Map<String, dynamic>? query,
    String? token,
    required Map<String, dynamic> body,
    FormData? multiPartBody,
  }) async =>
      await dio.post(
        url,
        queryParameters: query,
        data: multiPartBody ?? body,
        options: Options(
          headers: {
            if (token != null) 'Authorization': 'Bearer $token',
          },
        ),
      );

  Future<Response> putData({
    required String url,
    required Map<String, dynamic> data,
    Map<String, dynamic>? query,
  }) async =>
      dio.put(
        url,
        queryParameters: query,
        data: data,
      );
}

class DioHelperStripe {
  static final instance = DioHelperStripe._();

  static Dio dio = Dio(
    BaseOptions(
      baseUrl: baseUrlStripe,
      headers: {
        'Authorization': 'Bearer """"stripeSecretKey""""',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      receiveDataWhenStatusError: true,
    ),
  );

  //Singleton
  DioHelperStripe._() {
    // Attach Logger
    if (kDebugMode) dio.interceptors.add(_logger);
  }

  // Logger
  static final PrettyDioLogger _logger = PrettyDioLogger(
    requestBody: true,
    responseBody: true,
    requestHeader: true,
    error: true,
  );

  static init() {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrlStripe,
        headers: {
          'Authorization': 'Bearer """"stripeSecretKey""""',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        receiveDataWhenStatusError: true,
      ),
    );
  }

  Future<Response> postData(
    String url, {
    Map<String, dynamic>? query,
    required Map<String, dynamic> body,
  }) async =>
      await dio.post(
        url,
        queryParameters: query,
        data: body,
        // options: Options(
        //   headers: {
        //     'Authorization': 'Bearer $stripeSecretKey',
        //     'Content-Type': 'application/x-www-form-urlencoded',
        //   },
        // ),
      );
}
