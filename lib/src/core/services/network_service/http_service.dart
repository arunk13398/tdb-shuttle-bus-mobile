import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import '../../utils/api_failure.dart';
import '../../utils/navigator_service.dart';
import '../shared_pref_service/pref_utils.dart';
import 'helper_network_service/helper_network_service.dart';

mixin HttpService {
  final http.Client client = http.Client();

  Future<Either<ApiFailure, E>> patchRequest<E>(
      String url,
      Map<String, String> body,
      E Function(Object?) fromJsonE,
      String Function(Map<String, dynamic>?) readAPIError,
      {bool hasAuth = true,
      bool isFormData = false}) async {
    var headers = getHeader(hasAuth: hasAuth);
    var request = http.Request('PATCH', Uri.parse(url));
    request.bodyFields = body;
    request.headers.addAll(headers);

    http.StreamedResponse response = await request.send();

    if (response.statusCode == 200) {
      final responseObj = fromJsonE(await response.stream.bytesToString());

      return Right(responseObj);
    } else {
      return const Left(
        ApiFailure.serverError(message: 'An unknown error occurred.!'),
      );
    }
  }

  Future<Either<ApiFailure, E>> postRequest<E>(
    String url,
    Map<String, dynamic> body,
    String file,
    String fileName,
    E Function(Object?) fromJsonE,
    String Function(Map<String, dynamic>?) readAPIError, {
    required BaseURLType type,
    bool hasAuth = true,
  }) async {
    String baseUrl = '${getBaseUrl(type)}$url';
    var headers = getHeader(hasAuth: hasAuth, isFormData: true);
    var request = http.MultipartRequest('POST', Uri.parse(baseUrl));
    if (file.startsWith('/')) {
      request.files.add(await http.MultipartFile.fromPath(fileName, file));
    }
    request.fields.addAll(convertToFormData(body));
    request.headers.addAll(headers);
    http.StreamedResponse response = await request.send();
    if (response.statusCode == 200 || response.statusCode == 201) {
      final responseObj = fromJsonE(await response.stream.bytesToString());
      return Right(responseObj);
    } else {
      return const Left(
        ApiFailure.serverError(message: 'An unknown error occurred.!'),
      );
    }
  }

  Future<Either<ApiFailure, E>> post<E>(
      String url,
      Map<String, dynamic> body,
      E Function(dynamic) fromJsonE,
      String Function(Map<String, dynamic>?) readAPIError,
      {bool hasAuth = true,
      bool isFormData = false,
      BaseURLType type = BaseURLType.main,
      Map<String, String>? customHeaders,
      }) async {
    return sendRequest<E>(
      url,
      body,
      fromJsonE,
      readAPIError,
      customHeaders,
      RequestType.POST,
      hasAuth: hasAuth,
      isFormData: isFormData,
      baseType: type,
    );
  }

  Future<Either<ApiFailure, E>> put<E>(
    String url,
    dynamic body,
    E Function(Object?) fromJsonE,
    String Function(Map<String, dynamic>?) readAPIError, {
    bool hasAuth = true,
    BaseURLType type = BaseURLType.main,
  }) async {
    return sendRequest<E>(
      url,
      body,
      fromJsonE,
      readAPIError,
      null,
      RequestType.PUT,
      hasAuth: hasAuth,
      baseType: type,
    );
  }

  Future<Either<ApiFailure, E>> patch<E>(
    String url,
    Map<String, dynamic> body,
    E Function(Object?) fromJsonE,
    String Function(Map<String, dynamic>?) readAPIError, {
    bool hasAuth = true,
    BaseURLType type = BaseURLType.main,
  }) async {
    return sendRequest<E>(
      url,
      body,
      fromJsonE,
      readAPIError,
      null,
      RequestType.PATCH,
      hasAuth: hasAuth,
      baseType: type,
    );
  }

  Future<Either<ApiFailure, E>> get<E>(
    String url,
    E Function(Object?) fromJsonE,
    String Function(Map<String, dynamic>?) readAPIError, {
    bool hasAuth = true,
    BaseURLType type = BaseURLType.main,
    Map<String, String>? customHeaders,
  }) async {
    return sendRequest<E>(
      url,
      null,
      fromJsonE,
      readAPIError,
      customHeaders,
      RequestType.GET,
      hasAuth: hasAuth,
      baseType: type,
    );
  }

  Future<Either<ApiFailure, E>> delete<E>(
    String url,
    E Function(Object?) fromJsonE,
    String Function(Map<String, dynamic>?) readAPIError, {
    bool hasAuth = true,
    BaseURLType type = BaseURLType.main,
  }) async {
    return sendRequest<E>(
      url,
      null,
      fromJsonE,
      readAPIError,
      null,
      RequestType.DELETE,
      hasAuth: hasAuth,
      baseType: type,
    );
  }

  Future<Either<ApiFailure, E>> sendRequest<E>(
      String url,
      body,
      E Function(Object?) fromJsonE,
      String Function(Map<String, dynamic>?) readAPIError,
      Map<String, String>? customHeaders,
      RequestType type, {
        BaseURLType baseType = BaseURLType.main,
        bool hasAuth = true,
        bool isFormData = false,
      }) async {

    // isConnected();
    // bool connected = await isConnected();
    //   if (connected==false) {
    //     WidgetsBinding.instance.addPostFrameCallback((_) {
    //       showConnectivityLost(NavigatorService.navigatorKey.currentContext!);
    //     });
    //   }

    String baseUrl = '${getBaseUrl(baseType)}$url';
    final defaultHeaders = await getHeader(hasAuth: hasAuth);
    final headers = {...defaultHeaders, ...?customHeaders};

    try {
      var response = switch (type) {
        RequestType.GET => await client.get(
          Uri.parse(baseUrl),
          headers: headers
        ),
        RequestType.POST => await client.post(
          Uri.parse(baseUrl),
          body: isFormData ? convertToFormData(body) : jsonEncode(body),
          headers: headers,
        ),
        RequestType.PATCH => await client.patch(
          Uri.parse(baseUrl),
          body: jsonEncode(body),
          headers: headers,
        ),
        RequestType.PUT => await client.put(
          Uri.parse(baseUrl),
          body: jsonEncode(body),
          headers: headers,
        ),
        RequestType.DELETE => await client.delete(
          Uri.parse(baseUrl),
          body: jsonEncode(body),
          headers: headers,
        ),
      };

      final decodedBody = response.bodyBytes.isNotEmpty
          ? Utf8Decoder().convert(response.bodyBytes)
          : null;
      dynamic decodedJson = decodedBody != null ? jsonDecode(decodedBody) : null;
      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseObj = fromJsonE(decodedJson);
        return Right(responseObj);
      } else if (response.statusCode == 401) {
        PrefServices.clearData();
        // BlocProvider.of<SettingsBloc>(NavigatorService.navigatorKey.currentContext!)
        //     .add(LogoutEvent());
        NavigatorService.navigatorKey.currentContext!.go('/login');
        return Left(ApiFailure.serverError(message: 'sessionExpired'));
      } else {
        return Left(ApiFailure.serverError(message: readAPIError(decodedJson)));
      }
    } catch (e) {
      return const Left(ApiFailure.clientError(message: 'Please reach after sometimes'));
    }
  }
}

Map<String, String> convertToFormData(Map<String, dynamic> data) {
  return data.map((key, value) => MapEntry(key, value.toString()));
}

Future<dynamic> decodeResponse(http.Response response) async {
  if (response.body.isNotEmpty) {
    return jsonDecode(response.body);
  } else {
    return null;
  }
}

enum RequestType { POST, PATCH, GET, PUT, DELETE }

Map<String, String> getHeader({bool hasAuth = true, bool isFormData = false}) {
  String? token = PrefServices().checkToken();
  Map<String, String> map = hasAuth
      ? isFormData
          ? {
              'Authorization': 'Bearer $token',
              // 'Content-Type': 'multipart/form-data',
            }
          : {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            }
      : {
          'Content-Type': 'application/json',
        };
  return map;
}
