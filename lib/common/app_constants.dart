import 'dart:io';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:restart_tagxi/db/app_database.dart';
import '../features/language/domain/models/language_listing_model.dart';

class AppConstants {
  static const String title = 'Loader Xpress';
  static const String baseUrl = 'https://loaderxpress.com/';
  static String firbaseApiKey = (Platform.isAndroid)
      ? "AIzaSyCFX2lSjB1g66i-ELaQD8CewxfmSD_J1q4"
      : "AIzaSyAPM5jPpDIsgPN8ghR8jH2vRL3_hGr1M48";
  static String firebaseAppId = (Platform.isAndroid)
      ? "1:455327774638:android:12663dd045a5cdda4c7a3f"
      : "1:455327774638:ios:063db3d763e1ab424c7a3f";
  static String firebasemessagingSenderId = "455327774638";
  static String firebaseProjectId = "loader-xpress";

  static String mapKey = 'AIzaSyBM2EZFnggsb5ZzmI_nEa4aQvl3LNGYOfg';
  static const String stripPublishKey = '';

//   static List<LocaleLanguageList> languageList = [
  static List<LocaleLanguageList> languageList = [
    LocaleLanguageList(name: 'English', lang: 'en'),
    // LocaleLanguageList(name: 'Arabic', lang: 'ar'),
    // LocaleLanguageList(name: 'Azerbaijani', lang: 'az'),
    // LocaleLanguageList(name: 'French', lang: 'fr'),
    // LocaleLanguageList(name: 'Spanish', lang: 'es'),
    LocaleLanguageList(name: 'Hindi', lang: 'hi'),
    LocaleLanguageList(name: 'Kannada', lang: 'kn'),
    LocaleLanguageList(name: 'Tamil', lang: 'ta'),
    LocaleLanguageList(name: 'Telugu', lang: 'te'),
    LocaleLanguageList(name: 'Malayalam', lang: 'ml'),
  ];

  static String packageName = 'com.loaderxpress.user';
  static String signKey = '';
  static LatLng currentLocations = const LatLng(0, 0);
}

AppDatabase db = AppDatabase();
bool isAppMapChange = false;
