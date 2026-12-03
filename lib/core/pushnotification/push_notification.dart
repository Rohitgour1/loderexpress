import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path_provider/path_provider.dart';

import 'package:flutter/foundation.dart';
import '../../common/app_audio.dart';
import '../../common/app_arguments.dart';
import '../../core/utils/custom_dialoges.dart';
import '../../core/utils/custom_loader.dart';
import '../../features/bulk_booking/presentation/pages/bulk_booking_detail_page.dart';

FirebaseMessaging messaging = FirebaseMessaging.instance;
FlutterLocalNotificationsPlugin fltNotification =
    FlutterLocalNotificationsPlugin();
FlutterLocalNotificationsPlugin rideNotification =
    FlutterLocalNotificationsPlugin();
var androiInit =
    const AndroidInitializationSettings('@mipmap/ic_launcher'); //for logo
var iosInit = const DarwinInitializationSettings(
  defaultPresentAlert: true,
  defaultPresentBadge: true,
  defaultPresentSound: true,
);

var androidDetails = const AndroidNotificationDetails(
  '54321',
  'normal_notification',
  enableVibration: true,
  enableLights: true,
  importance: Importance.high,
  playSound: true,
  priority: Priority.high,
  visibility: NotificationVisibility.private,
);

var iosDetails = const DarwinNotificationDetails(
    presentAlert: true, presentBadge: true, presentSound: true);

bool isGeneral = false;
String latestNotification = '';
int id = 0;

class PushNotification {
  void notificationTapBackground(NotificationResponse notificationResponse) {
    isGeneral = true;
    if (notificationResponse.payload != null &&
        (notificationResponse.payload!.startsWith('bulk-booking:') ||
            notificationResponse.payload!.startsWith('bulk_booking:'))) {
      final id = notificationResponse.payload!.split(':').last;
      if (id.isNotEmpty && navigatorKey.currentState != null) {
        navigatorKey.currentState!.pushNamed(
          BulkBookingDetailPage.routeName,
          arguments: BulkBookingDetailArguments(id: id),
        );
      }
    }
  }

  var generalNotificationDetails =
      NotificationDetails(android: androidDetails, iOS: iosDetails);

  var initSetting = InitializationSettings(android: androiInit, iOS: iosInit);

  Future<String> _downloadAndSaveFile(String url, String fileName) async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final String filePath = '${directory.path}/$fileName';
    final Response response = await Dio().get(url);
    final File file = File(filePath);
    await file.writeAsBytes(response.data);
    return filePath;
  }

  Future<Uint8List> _getByteArrayFromUrl(String url) async {
    final Response response = await Dio().get(url);
    return response.data;
  }

  Future<void> _showBigPictureNotificationURLGeneral(message) async {
    latestNotification = message['message'];
    if (Platform.isAndroid) {
      final ByteArrayAndroidBitmap bigPicture =
          ByteArrayAndroidBitmap(await _getByteArrayFromUrl(message['image']));
      final BigPictureStyleInformation bigPictureStyleInformation =
          BigPictureStyleInformation(bigPicture);
      final AndroidNotificationDetails androidNotificationDetails =
          AndroidNotificationDetails(
        'notification_1',
        'general image notification',
        channelDescription: 'general notification with image',
        styleInformation: bigPictureStyleInformation,
        enableVibration: true,
        enableLights: true,
        importance: Importance.high,
        playSound: true,
        priority: Priority.high,
        visibility: NotificationVisibility.public,
      );
      final NotificationDetails notificationDetails =
          NotificationDetails(android: androidNotificationDetails);
      fltNotification.initialize(
          settings: initSetting,
          onDidReceiveNotificationResponse: notificationTapBackground,
          onDidReceiveBackgroundNotificationResponse:
              notificationTapBackground);
      await fltNotification.show(
          id: id++,
          title: message['title'],
          body: message['message'],
          notificationDetails: notificationDetails);
    } else {
      final String bigPicturePath = await _downloadAndSaveFile(
          Uri.parse(message['image']).toString(), 'bigPicture.jpg');
      final DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          attachments: <DarwinNotificationAttachment>[
            DarwinNotificationAttachment(
              bigPicturePath,
            )
          ]);

      final NotificationDetails notificationDetails =
          NotificationDetails(iOS: iosDetails);
      fltNotification.initialize(
          settings: initSetting,
          onDidReceiveNotificationResponse: notificationTapBackground,
          onDidReceiveBackgroundNotificationResponse:
              notificationTapBackground);
      await fltNotification.show(
          id: id++,
          title: message['title'],
          body: message['message'],
          notificationDetails: notificationDetails);
    }
  }

  Future<void> showOtpNotification(message) async {
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
      'notification_1',
      'ride notification',
      channelDescription: 'ride notification',
      enableVibration: true,
      enableLights: true,
      importance: Importance.high,
      playSound: true,
      priority: Priority.high,
      visibility: NotificationVisibility.public,
    );
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    const NotificationDetails notificationDetails = NotificationDetails(
        android: androidNotificationDetails, iOS: iosDetails);
    rideNotification.initialize(settings: initSetting);
    await rideNotification.show(
        id: id++,
        title: message.title.toString(),
        body: message.body.toString(),
        notificationDetails: notificationDetails);
  }

  Future<void> _showGeneralNotification(message) async {
    latestNotification = message['message'];
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails('notification_1', 'general notification',
            channelDescription: 'general notification',
            enableVibration: true,
            enableLights: true,
            importance: Importance.high,
            playSound: true,
            priority: Priority.high,
            visibility: NotificationVisibility.public,
            fullScreenIntent: true);
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true, presentBadge: true, presentSound: true);
    const NotificationDetails notificationDetails = NotificationDetails(
        android: androidNotificationDetails, iOS: iosDetails);
    fltNotification.initialize(
        settings: initSetting,
        onDidReceiveNotificationResponse: notificationTapBackground,
        onDidReceiveBackgroundNotificationResponse: notificationTapBackground);
    await fltNotification.show(
        id: id++,
        title: message['title'],
        body: message['message'],
        notificationDetails: notificationDetails);
  }

  Future<void> showRideNotification(message) async {
    String title = '';
    String body = '';
    if (message is RemoteNotification) {
      title = message.title ?? '';
      body = message.body ?? '';
    } else if (message is Map) {
      title = message['title']?.toString() ?? '';
      body = message['body']?.toString() ?? message['message']?.toString() ?? '';
    } else {
      try {
        title = (message?.title ?? '').toString();
        body = (message?.body ?? '').toString();
      } catch (_) {}
    }

    final bool isAccepted = title.toLowerCase().contains('trip request accepted') ||
        body.toLowerCase().contains('trip request accepted');

    if (isAccepted) {
      playTripAcceptedSound();
    }

    final AndroidNotificationDetails androidNotificationDetails = isAccepted
        ? const AndroidNotificationDetails(
            'trip_request_accepted_channel_v1',
            'Trip Request Accepted Notifications',
            channelDescription: 'Notifications for accepted trip requests',
            enableVibration: true,
            enableLights: true,
            importance: Importance.max,
            playSound: true,
            sound: RawResourceAndroidNotificationSound('loaderxpress'),
            priority: Priority.max,
            fullScreenIntent: true,
            visibility: NotificationVisibility.public,
            category: AndroidNotificationCategory.status,
            audioAttributesUsage: AudioAttributesUsage.notificationRingtone,
          )
        : const AndroidNotificationDetails(
            'notification_1',
            'ride notification',
            channelDescription: 'ride notification',
            enableVibration: true,
            enableLights: true,
            importance: Importance.high,
            playSound: true,
            priority: Priority.high,
            visibility: NotificationVisibility.public,
          );

    final DarwinNotificationDetails iosDetails = isAccepted
        ? const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
            sound: 'loaderxpress.mp3',
          )
        : const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          );

    final NotificationDetails notificationDetails = NotificationDetails(
        android: androidNotificationDetails, iOS: iosDetails);
    rideNotification.initialize(settings: initSetting);
    await rideNotification.show(
        id: id++,
        title: title.isNotEmpty ? title : (message?.title ?? '').toString(),
        body: body.isNotEmpty ? body : (message?.body ?? '').toString(),
        notificationDetails: notificationDetails);
  }

  Future<void> initMessaging() async {
    await fltNotification.initialize(settings: initSetting);

    final androidPlugin = fltNotification
        .resolvePlatformSpecificImplementation<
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
        audioAttributesUsage: AudioAttributesUsage.notificationRingtone,
      ),
    );

    await FirebaseMessaging.instance.requestPermission();

    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message?.data != null) {
        if (message!.data['push_type'].toString() == 'bulk-booking' ||
            message.data['push_type'].toString() == 'bulk_booking') {
          final id = message.data['bulk_booking_id'] ?? message.data['id'];
          if (id != null && navigatorKey.currentState != null) {
            navigatorKey.currentState!.pushNamed(
              BulkBookingDetailPage.routeName,
              arguments: BulkBookingDetailArguments(id: id),
            );
          }
        } else if (message.data['notification_enum'] == 'delivery_location_mismatch' ||
            message.data['action'] == 'delivery_location_mismatch') {
          final ctx = navigatorKey.currentContext;
          if (ctx != null && ctx.mounted) {
            final distStr = message.data['distance_meters']?.toString() ?? '0';
            final dist = double.tryParse(distStr) ?? 0.0;
            showDeliveryMismatchPopup(
              context: ctx,
              title: message.data['title']?.toString() ?? 'Delivery Location Mismatch',
              message: message.data['message']?.toString() ??
                  'Your driver is attempting to deliver your parcel at a location different from your selected drop location.',
              distanceMeters: dist,
            );
          }
        }
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (message.data['push_type'].toString() == 'bulk-booking' ||
          message.data['push_type'].toString() == 'bulk_booking') {
        final id = message.data['bulk_booking_id'] ?? message.data['id'];
        if (id != null && navigatorKey.currentState != null) {
          navigatorKey.currentState!.pushNamed(
            BulkBookingDetailPage.routeName,
            arguments: BulkBookingDetailArguments(id: id),
          );
        }
      } else if (message.data['notification_enum'] == 'delivery_location_mismatch' ||
          message.data['action'] == 'delivery_location_mismatch') {
        final ctx = navigatorKey.currentContext;
        if (ctx != null && ctx.mounted) {
          final distStr = message.data['distance_meters']?.toString() ?? '0';
          final dist = double.tryParse(distStr) ?? 0.0;
          showDeliveryMismatchPopup(
            context: ctx,
            title: message.data['title']?.toString() ?? 'Delivery Location Mismatch',
            message: message.data['message']?.toString() ??
                'Your driver is attempting to deliver your parcel at a location different from your selected drop location.',
            distanceMeters: dist,
          );
        }
      }
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      RemoteNotification? notification = message.notification;
      final String title = (notification?.title ??
              message.data['title'] ??
              message.data['message'] ??
              '')
          .toString();
      final String body = (notification?.body ??
              message.data['body'] ??
              message.data['message'] ??
              '')
          .toString();
      final bool isAccepted =
          title.toLowerCase().contains('trip request accepted') ||
              body.toLowerCase().contains('trip request accepted');

      if (isAccepted) {
        playTripAcceptedSound();
      }

      if (message.data['notification_enum'] == 'delivery_location_mismatch' ||
          message.data['action'] == 'delivery_location_mismatch') {
        final ctx = navigatorKey.currentContext;
        if (ctx != null && ctx.mounted) {
          final distStr = message.data['distance_meters']?.toString() ?? '0';
          final dist = double.tryParse(distStr) ?? 0.0;
          showDeliveryMismatchPopup(
            context: ctx,
            title: title.isNotEmpty ? title : 'Delivery Location Mismatch',
            message: body.isNotEmpty
                ? body
                : 'Your driver is attempting to deliver your parcel at a location different from your selected drop location.',
            distanceMeters: dist,
          );
        }
      }

      if (message.data['push_type'].toString() == 'bulk-booking' ||
          message.data['push_type'].toString() == 'bulk_booking') {
        _showBulkBookingNotification(message.data);
      } else if (notification != null) {
        if (message.data['push_type'].toString() == 'general') {
          // latestNotification = message.data['message'];
          if (message.data['image'] != null &&
              message.data['image'].toString().isNotEmpty) {
            _showBigPictureNotificationURLGeneral(message.data);
          } else {
            _showGeneralNotification(message.data);
          }
        } else {
          showRideNotification(message.notification);
        }
      } else if (isAccepted) {
        showRideNotification(message.data);
      }
    });
  }

  Future<void> _showBulkBookingNotification(Map<dynamic, dynamic> message) async {
    final bulkId = (message['bulk_booking_id'] ?? message['id'])?.toString() ?? '';
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
      'bulk_booking_channel',
      'Bulk Booking Notifications',
      channelDescription: 'Notifications for bulk bookings',
      enableVibration: true,
      enableLights: true,
      importance: Importance.max,
      playSound: true,
      priority: Priority.high,
      visibility: NotificationVisibility.public,
    );
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    final NotificationDetails notificationDetails =
        const NotificationDetails(android: androidNotificationDetails, iOS: iosDetails);

    fltNotification.initialize(
      settings: initSetting,
      onDidReceiveNotificationResponse: (response) {
        if (bulkId.isNotEmpty && navigatorKey.currentState != null) {
          navigatorKey.currentState!.pushNamed(
            BulkBookingDetailPage.routeName,
            arguments: BulkBookingDetailArguments(id: bulkId),
          );
        }
      },
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    await fltNotification.show(
      id: id++,
      title: message['title']?.toString() ?? 'Bulk Booking Update',
      body: message['message']?.toString() ??
          message['body']?.toString() ??
          'Your bulk booking has an update',
      notificationDetails: notificationDetails,
      payload: 'bulk-booking:$bulkId',
    );
  }
}
