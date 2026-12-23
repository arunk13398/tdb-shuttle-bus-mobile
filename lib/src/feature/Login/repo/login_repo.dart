import 'package:dartz/dartz.dart';

import '../../../core/utils/api_failure.dart';
import '../model/login_check_model.dart';

abstract class LoginRepo {
  Future<Either<ApiFailure, String>> login(LoginCheckModel model);
  Future<Either<ApiFailure, String>> refreshToken(String refreshToken);
}