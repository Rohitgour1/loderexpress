import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../../di/locator.dart' as locator;
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../core/pushnotification/push_notification.dart';
import '../core/utils/connectivity_check.dart';
import 'common.dart';

Future<void> commonSetup() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (AppConstants.stripPublishKey.isNotEmpty) {
    Stripe.publishableKey = AppConstants.stripPublishKey;
    Stripe.merchantIdentifier =
        'merchant.com.example'; // Replace with your Apple Pay merchant identifier (if applicable)
    Stripe.urlScheme = 'flutterstripe';
    await Stripe.instance.applySettings();
  }

  SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: AppColors.lightSecondary,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.black,
  ));
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  ConnectivityService().initialize();
  try {
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }
  } catch (e) {
    debugPrint('Notification permission error: $e');
  }

  try {
    if (AppConstants.packageName == '' || AppConstants.signKey == '') {
      var val = await PackageInfo.fromPlatform();
      AppConstants.packageName = val.packageName;
      AppConstants.signKey = val.buildSignature;
    }
  } catch (e) {
    debugPrint('PackageInfo error: $e');
  }

  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase init error: $e');
  }
  await locator.init();

  try {
    await PushNotification().initMessaging();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  } catch (e) {
    debugPrint('PushNotification init error: $e');
  }

  // Bloc.observer = const SimpleBlocObserver();
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  final String title = (message.notification?.title ??
          message.data['title'] ??
          message.data['message'] ??
          '')
      .toString();
  final String body = (message.notification?.body ??
          message.data['body'] ??
          message.data['message'] ??
          '')
      .toString();
  if (title.toLowerCase().contains('trip request accepted') ||
      body.toLowerCase().contains('trip request accepted')) {
    final FlutterLocalNotificationsPlugin flt =
        FlutterLocalNotificationsPlugin();
    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosInit = DarwinInitializationSettings();
    await flt.initialize(
        settings: const InitializationSettings(
            android: androidInit, iOS: iosInit));

    final androidPlugin = flt.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        'trip_request_accepted_channel_v1',
        'Trip Request Accepted Notifications',
        description: 'Notifications for accepted trip requests',
        importance: Importance.max,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('loaderxpress'),
        enableVibration: true,
        enableLights: true,
        showBadge: true,
      ),
    );

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'trip_request_accepted_channel_v1',
      'Trip Request Accepted Notifications',
      channelDescription: 'Notifications for accepted trip requests',
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('loaderxpress'),
      enableVibration: true,
      enableLights: true,
      fullScreenIntent: true,
      visibility: NotificationVisibility.public,
      category: AndroidNotificationCategory.status,
    );
    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(sound: 'loaderxpress.mp3'),
    );
    await flt.show(
      id: DateTime.now().millisecond,
      title: title.isNotEmpty ? title : 'Trip Request Accepted',
      body: body,
      notificationDetails: notificationDetails,
    );
  }
}

class SimpleBlocObserver extends BlocObserver {
  const SimpleBlocObserver();

  @override
  void onCreate(BlocBase<dynamic> bloc) {
    super.onCreate(bloc);
    debugPrint('onCreate -- bloc: ${bloc.runtimeType}');
  }

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    debugPrint('onEvent -- bloc: ${bloc.runtimeType}, event: $event');
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    debugPrint('onChange -- bloc: ${bloc.runtimeType}, change: $change');
  }

  @override
  void onTransition(
    Bloc<dynamic, dynamic> bloc,
    Transition<dynamic, dynamic> transition,
  ) {
    super.onTransition(bloc, transition);
    debugPrint(
        'onTransition -- bloc: ${bloc.runtimeType}, transition: $transition');
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    debugPrint('onError -- bloc: ${bloc.runtimeType}, error: $error');
    super.onError(bloc, error, stackTrace);
  }

  @override
  void onClose(BlocBase<dynamic> bloc) {
    super.onClose(bloc);
    debugPrint('onClose -- bloc: ${bloc.runtimeType}');
  }
}
