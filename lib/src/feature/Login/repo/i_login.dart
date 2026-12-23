import 'package:shuttle_bus/src/feature/Login/repo/login_repo.dart';
import 'package:dartz/dartz.dart';
import '../../../core/services/network_service/http_service.dart';
import '../../../core/utils/api_endpoints.dart';
import '../../../core/utils/api_failure.dart';
import '../model/login_check_model.dart';

// @Injectable(as: LoginRepo)
class ILogin extends LoginRepo with HttpService {
  @override
  Future<Either<ApiFailure, String>> login(LoginCheckModel model) {
    return super.post(APIEndpoints.login, model.toJson(), (p0) {
      try {
        return 'Success';
        // return LoginModel.fromJson(p0);
      } catch (e) {
        throw FormatException('Error$e');
      }
    }, (p0) => p0?['message'].toString() ?? '', hasAuth: false);
  }

  @override
  Future<Either<ApiFailure, String>> refreshToken(String refreshToken) {
    return super
        .post(APIEndpoints.refreshToken, {'refresh_token': refreshToken}, (p0) {
      try {
        return 'Success';
        // return ResponseModel.fromJson(p0);
      } catch (e) {
        throw FormatException('Error $e');
      }
    }, (p0) {
      // PrefServices.clearData();
      // BlocProvider.of<SettingsBloc>(
      //     NavigatorService.navigatorKey.currentContext!);
      return 'relogin';
    }, hasAuth: false);
  }

  /// Get method
  // @override
  // Future<Either<ApiFailure, String>> getFunction(String id) {
  //   return super.get(
  //       '${APIEndpoints.apiend}?facilitID=$id',
  //           (p0) {
  //         try {
  //           return 'Success';
  //           // return Model.fromJson(p0 as Map<String, dynamic>);
  //         } catch (e) {
  //           print('Error decoding JSON: $e');
  //           return 'Failure';
  //           // return Model();
  //         }
  //       }, (p0) => 'Something Went wrong', type: BaseURLType.main);
  // }

  ///Put method
  // @override
  // Future<Either<ApiFailure, String>> getPut(String model) {
  //   return super.put(
  //     '${APIEndpoints.endpoint}/${model.id}/',
  //     model.toJson(),
  //         (p0) {
  //       try {
  //         return 'Success';
  //       } catch (e) {
  //         throw FormatException('Error decording JSON: $e');
  //       }
  //     },
  //         (p0) {
  //       return 'Something went wrong';
  //     },
  //     type: BaseURLType.main,
  //   );
  // }

  /// delete method
  // @override
  // Future<Either<ApiFailure, String>> getDelete(String id) {
  //   return super.delete('${APIEndpoints.apiendpoit}$id',
  //           (p0) {
  //         try {
  //           return 'Success';
  //         } catch (e) {
  //           throw FormatException('Error $e');
  //         }
  //       }, (p0) => p0?['message'].toString() ?? '',
  //       type: BaseURLType.main
  //   );
  // }
}
