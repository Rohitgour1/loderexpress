import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../../core/network/exceptions.dart';
import '../../../../core/network/network.dart';
import '../../domain/models/common_module_model.dart';
import '../../domain/models/country_list_model.dart';
import '../../domain/models/login_model.dart';
import '../../domain/models/register_model.dart';
import '../../domain/models/verify_user_res_model.dart';
import '../../domain/repositories/auth_repo.dart';
import '../repository/auth_api.dart';
import '../../domain/models/send_email_otp_res_model.dart';
import '../../domain/models/send_mobile_otp_res_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthApi _authApi;

  AuthRepositoryImpl(this._authApi);

  bool _isHttpSuccess(Response response) {
    final code = response.statusCode ?? 500;
    if (code < 200 || code >= 300) return false;
    if (response.data is Map && response.data['success'] == false) return false;
    return true;
  }

  String _extractErrorMessage(Response response, [String defaultMsg = 'Request failed']) {
    if (response.data is Map) {
      final map = response.data as Map;
      if (map['errors'] != null) {
        final errors = map['errors'];
        if (errors is Map && errors.isNotEmpty) {
          if (errors['otp'] != null && errors['otp'] is List && (errors['otp'] as List).isNotEmpty) {
            return errors['otp'][0].toString();
          }
          if (errors['mobile'] != null && errors['mobile'] is List && (errors['mobile'] as List).isNotEmpty) {
            return errors['mobile'][0].toString();
          }
          if (errors['email'] != null && errors['email'] is List && (errors['email'] as List).isNotEmpty) {
            return errors['email'][0].toString();
          }
          if (errors['password'] != null && errors['password'] is List && (errors['password'] as List).isNotEmpty) {
            return errors['password'][0].toString();
          }
          if (errors['message'] != null) {
            return errors['message'].toString();
          }
          final first = errors.values.first;
          if (first is List && first.isNotEmpty) {
            return first[0].toString();
          }
          return first.toString();
        } else if (errors is List && errors.isNotEmpty) {
          return errors[0].toString();
        } else if (errors is String && errors.isNotEmpty) {
          return errors;
        }
      }
      if (map['message'] != null && map['message'].toString().isNotEmpty) {
        return map['message'].toString();
      }
      if (map['error'] != null && map['error'].toString().isNotEmpty) {
        return map['error'].toString();
      }
    }
    return defaultMsg;
  }
  // CountryList
  @override
  Future<Either<Failure, CountryListModel>> getCountryList() async {
    CountryListModel countryListResponseModel;
    try {
      Response response = await _authApi.getLanguagesApi();
      debugPrint('language : $response');

      if (response.data == null || response.data == '') {
        return Left(GetDataFailure(message: 'User bad request'));
      } else if (response.data.toString().contains('error')) {
        return Left(GetDataFailure(message: response.data['errors']));
      } else {
        if (response.statusCode == 400) {
          return Left(GetDataFailure(message: response.data["message"]));
        } else {
          countryListResponseModel = CountryListModel.fromJson(response.data);
        }
      }
    } on FetchDataException catch (e) {
      return Left(GetDataFailure(message: e.message));
    } on BadRequestException catch (e) {
      return Left(InPutDataFailure(message: e.message));
    }

    return Right(countryListResponseModel);
  }

  // VerifyUser
  @override
  Future<Either<Failure, VeifyUserResponseModel>> verifyUser(
      {required String emailOrMobileNumber,
      required bool isLoginByEmail}) async {
    VeifyUserResponseModel verifyUserResponseModel;
    try {
      Response response = await _authApi.verifyUserApi(
          emailOrMobileNumber: emailOrMobileNumber,
          isLoginByEmail: isLoginByEmail);
      debugPrint('verifyuser : $response');

      if (response.data == null || response.data == '') {
        return Left(GetDataFailure(message: 'User bad request'));
      } else if (response.data.toString().contains('error')) {
        return Left(GetDataFailure(message: response.data['errors']));
      } else {
        if (response.statusCode == 400) {
          return Left(GetDataFailure(message: response.data["message"]));
        } else {
          verifyUserResponseModel =
              VeifyUserResponseModel.fromJson(response.data);
        }
      }
    } on FetchDataException catch (e) {
      return Left(GetDataFailure(message: e.message));
    } on BadRequestException catch (e) {
      return Left(InPutDataFailure(message: e.message));
    }
    return Right(verifyUserResponseModel);
  }

  // CommonModuleCheck
  @override
  Future<Either<Failure, CommonModuleModel>> commonModuleCheck() async {
    CommonModuleModel commonModuleResponseModel;
    try {
      Response response = await _authApi.commonModuleCheckApi();
      debugPrint('getUserHistoryDetails : $response');

      if (response.data == null || response.data == '') {
        return Left(GetDataFailure(message: 'User bad request'));
      } else if (response.data.toString().contains('error')) {
        return Left(GetDataFailure(message: response.data['errors']));
      } else {
        if (response.statusCode == 400) {
          return Left(GetDataFailure(message: response.data["message"]));
        } else {
          commonModuleResponseModel = CommonModuleModel.fromJson(response.data);
        }
      }
    } on FetchDataException catch (e) {
      return Left(GetDataFailure(message: e.message));
    } on BadRequestException catch (e) {
      return Left(InPutDataFailure(message: e.message));
    }
    return Right(commonModuleResponseModel);
  }

  // SendMobileOtp
  @override
  Future<Either<Failure, SendMobileOtpResponseModel>> sendMobileOtp(
      {required String mobileNumber, required String dialCode}) async {
    try {
      Response response = await _authApi.sendMobileOtpApi(
          mobileNumber: mobileNumber, dialCode: dialCode);
      debugPrint('sendMobileOtp : $response');

      if (!_isHttpSuccess(response)) {
        return Left(GetDataFailure(
          message: _extractErrorMessage(response, 'Failed to send OTP'),
          statusCode: response.statusCode,
        ));
      }
      return Right(SendMobileOtpResponseModel.fromJson(response.data));
    } on FetchDataException catch (e) {
      return Left(GetDataFailure(message: e.message));
    } on BadRequestException catch (e) {
      return Left(InPutDataFailure(message: e.message));
    } catch (e) {
      return Left(GetDataFailure(message: e.toString()));
    }
  }

  // VerifyMobileOtp
  @override
  Future<Either<Failure, dynamic>> verifyMobileOtp(
      {required String mobileNumber, required String otp}) async {
    try {
      Response response = await _authApi.verifyMobileOtpApi(
          mobileNumber: mobileNumber, otp: otp);
      debugPrint('verifyMobileOtp : $response');

      if (!_isHttpSuccess(response)) {
        return Left(GetDataFailure(
          message: _extractErrorMessage(response, 'Invalid OTP'),
          statusCode: response.statusCode,
        ));
      }
      return Right(response.data);
    } on FetchDataException catch (e) {
      return Left(GetDataFailure(message: e.message));
    } on BadRequestException catch (e) {
      return Left(InPutDataFailure(message: e.message));
    } catch (e) {
      return Left(GetDataFailure(message: e.toString()));
    }
  }

  // SendEmailOtp
  @override
  Future<Either<Failure, dynamic>> sendEmailOtp(
      {required String emailAddress}) async {
    try {
      Response response =
          await _authApi.sendEmailOtpApi(emailAddress: emailAddress);
      debugPrint('sendEmailOtp : $response');

      if (!_isHttpSuccess(response)) {
        return Left(GetDataFailure(
          message: _extractErrorMessage(response, 'Failed to send OTP'),
          statusCode: response.statusCode,
        ));
      }
      return Right(SendEmailOtpResponseModel.fromJson(response.data));
    } on FetchDataException catch (e) {
      return Left(GetDataFailure(message: e.message));
    } on BadRequestException catch (e) {
      return Left(InPutDataFailure(message: e.message));
    } catch (e) {
      return Left(GetDataFailure(message: e.toString()));
    }
  }

  // VerifyEmailOtp
  @override
  Future<Either<Failure, dynamic>> verifyEmailOtp(
      {required String emailAddress, required String otp}) async {
    try {
      Response response = await _authApi.verifyEmailOtpApi(
          emailAddress: emailAddress, otp: otp);
      debugPrint('verifyEmailOtp : $response');

      if (!_isHttpSuccess(response)) {
        return Left(GetDataFailure(
          message: _extractErrorMessage(response, 'Invalid OTP'),
          statusCode: response.statusCode,
        ));
      }
      return Right(response.data);
    } on FetchDataException catch (e) {
      return Left(GetDataFailure(message: e.message));
    } on BadRequestException catch (e) {
      return Left(InPutDataFailure(message: e.message));
    } catch (e) {
      return Left(GetDataFailure(message: e.toString()));
    }
  }

  // UserLogin
  @override
  Future<Either<Failure, LoginResponseModel>> userLogin(
      {required String emailOrMobile,
      required String otp,
      required String password,
      required bool isOtpLogin,
      required bool isLoginByEmail}) async {
    try {
      Response response = await _authApi.userLoginApi(
          emailOrMobile: emailOrMobile,
          otp: otp,
          password: password,
          isOtpLogin: isOtpLogin,
          isLoginByEmail: isLoginByEmail);

      if (!_isHttpSuccess(response)) {
        return Left(GetDataFailure(
          message: _extractErrorMessage(response, 'Login failed'),
          statusCode: response.statusCode,
        ));
      }
      return Right(LoginResponseModel.fromJson(response.data));
    } on FetchDataException catch (e) {
      return Left(GetDataFailure(message: e.message));
    } on BadRequestException catch (e) {
      return Left(InPutDataFailure(message: e.message));
    } catch (e) {
      return Left(GetDataFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, RegisterResponseModel>> userRegister(
      {required String userName,
      required String mobileNumber,
      required String emailAddress,
      required String password,
      required String countryCode,
      required String gender,
      required String profileImage}) async {
    RegisterResponseModel userRegisterResponse;
    try {
      Response response = await _authApi.userRegisterApi(
          userName: userName,
          mobileNumber: mobileNumber,
          emailAddress: emailAddress,
          password: password,
          countryCode: countryCode,
          gender: gender,
          profileImage: profileImage);
      debugPrint('userRegister : $response');

      if (response.data == null || response.data == '') {
        return Left(GetDataFailure(message: 'User bad request'));
      } else if (response.data.toString().contains('error')) {
        if (response.data['errors']['email'] != null) {
          return Left(
              GetDataFailure(message: response.data['errors']['email'][0]));
        } else if (response.data['errors']['mobile'] != null) {
          return Left(
              GetDataFailure(message: response.data['errors']['mobile'][0]));
        } else {
          return Left(
              GetDataFailure(message: response.data['errors']['message']));
        }
      } else {
        if (response.statusCode == 400 || response.statusCode == 500) {
          return Left(GetDataFailure(message: response.data["message"]));
        } else {
          userRegisterResponse = RegisterResponseModel.fromJson(response.data);
        }
      }
    } on FetchDataException catch (e) {
      return Left(GetDataFailure(message: e.message));
    } on BadRequestException catch (e) {
      return Left(InPutDataFailure(message: e.message));
    }
    return Right(userRegisterResponse);
  }

  @override
  Future<Either<Failure, dynamic>> updatePassword(
      {required String emailOrMobile,
      required String password,
      required bool isLoginByEmail}) async {
    dynamic updateResponseModel;
    try {
      Response response = await _authApi.updatePasswordApi(
          emailOrMobile: emailOrMobile,
          password: password,
          isLoginByEmail: isLoginByEmail);
      debugPrint('updatePassword : $response');

      if (response.data == null || response.data == '') {
        return Left(GetDataFailure(message: 'User bad request'));
      } else if (response.data.toString().contains('error')) {
        if (response.data['errors']['email'] != null) {
          return Left(
              GetDataFailure(message: response.data['errors']['email'][0]));
        } else if (response.data['errors']['mobile'] != null) {
          return Left(
              GetDataFailure(message: response.data['errors']['mobile'][0]));
        } else {
          return Left(
              GetDataFailure(message: response.data['errors']['message']));
        }
      } else {
        if (response.statusCode == 400) {
          return Left(GetDataFailure(message: response.data["message"]));
        } else {
          updateResponseModel = response.data;
        }
      }
    } on FetchDataException catch (e) {
      return Left(GetDataFailure(message: e.message));
    } on BadRequestException catch (e) {
      return Left(InPutDataFailure(message: e.message));
    }
    return Right(updateResponseModel);
  }

  @override
  Future<Either<Failure, dynamic>> referralCode(
      {required String referralCode}) async {
    dynamic referralResponse;
    try {
      Response response =
          await _authApi.referralApi(referralCode: referralCode);
      debugPrint('getUserHistoryDetails : $response');

      if (response.data == null || response.data == '') {
        return Left(GetDataFailure(message: 'User bad request'));
      } else if (response.data.toString().contains('error')) {
        return Left(GetDataFailure(
            message: response.data['errors']["refferal_code"][0]));
      } else {
        if (response.statusCode == 400 || response.statusCode == 500) {
          return Left(GetDataFailure(message: response.data["message"]));
        } else {
          referralResponse = response.data;
        }
      }
    } on FetchDataException catch (e) {
      return Left(GetDataFailure(message: e.message));
    } on BadRequestException catch (e) {
      return Left(InPutDataFailure(message: e.message));
    }
    return Right(referralResponse);
  }
}
