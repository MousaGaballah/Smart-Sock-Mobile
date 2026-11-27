import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

import '../core/constants/app_constants.dart';
import '../models/live_sock_data.dart';

/// يمثل حدثًا من Firebase Realtime Database:
/// إما بيانات صالحة أو خطأ مصنف.
sealed class SockStreamEvent {
  const SockStreamEvent();
}

class SockDataEvent extends SockStreamEvent {
  final LiveSockData data;
  const SockDataEvent(this.data);
}

enum SockErrorType { permissionDenied, network, unknown }

class SockErrorEvent extends SockStreamEvent {
  final SockErrorType type;
  final String message;
  const SockErrorEvent(this.type, this.message);
}

/// مصنع stream خام (قيم Firebase قبل التحويل إلى DatabaseEvent).
/// الافتراضي يستخدم FirebaseDatabase.instance.ref(path).onValue.
typedef SockRawStreamFactory = Stream<Object?> Function();

/// يقرأ من /sock/live (أو أي مسار) ويصدر SockStreamEvent.
///
/// ملاحظة معمارية:
/// - [path] هو parameter تقني فقط (لاختبارات متعددة أو مسارات بديلة).
/// - لا يُعدّ آلية لعزل بيانات المرضى. عزل المرضى يتطلب تصميمًا منفصلًا
///   (Auth claims + Rules + ربط الجلسة) قبل تفعيله.
/// - /sock/live يمثل بيانات جهاز مشترك، وليس بيانات مريض محدد.
class SockRepository {
  final String path;
  final SockRawStreamFactory _rawStreamFactory;

  SockRepository({
    FirebaseDatabase? database,
    String? path,
    SockRawStreamFactory? rawStreamFactory,
  })  : path = path ?? AppConstants.liveDataPath,
        _rawStreamFactory = rawStreamFactory ??
            _defaultFactory(
              (database ?? FirebaseDatabase.instance)
                  .ref(path ?? AppConstants.liveDataPath),
            );

  static SockRawStreamFactory _defaultFactory(DatabaseReference ref) {
    return () => ref.onValue.map((event) => event.snapshot.value);
  }

  /// Stream من SockStreamEvent.
  ///
  /// - يستخدم [transform] لتحويل الأخطاء إلى أحداث عادية (SockErrorEvent)
  ///   بدلاً من تمريرها كأخطاء stream. هذا يضمن أن المستمع يستلم كل
  ///   الأخطاء كأحداث، ويستمر الاشتراك بعد الأخطاء العابرة.
  /// - يُغلق تلقائيًا عند إغلاق المصدر.
  Stream<SockStreamEvent> watch() {
    return _rawStreamFactory().transform(
      StreamTransformer<Object?, SockStreamEvent>.fromHandlers(
        handleData: (data, sink) {
          sink.add(mapRawToEvent(data));
        },
        handleError: (error, stackTrace, sink) {
          sink.add(mapError(error));
          // لا نُمرر الخطأ أكثر (بدون sink.addError) → الـ stream يستمر.
        },
        handleDone: (sink) => sink.close(),
      ),
    );
  }

  /// يحوّل قيمة Firebase الخام إلى SockDataEvent.
  /// - null (مسار فارغ) → SockDataEvent(LiveSockData.empty()).
  /// - Map صالحة → SockDataEvent(LiveSockData.fromMap(...)).
  static SockStreamEvent mapRawToEvent(Object? raw) {
    if (raw == null) {
      return SockDataEvent(LiveSockData.empty());
    }
    return SockDataEvent(LiveSockData.fromMap(raw));
  }

  /// يحوّل الأخطاء إلى SockErrorEvent مع رسائل مناسبة للواجهة.
  static SockStreamEvent mapError(Object error) {
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return const SockErrorEvent(
            SockErrorType.permissionDenied,
            'Permission denied. Unable to read device data.',
          );
        case 'network-request-failed':
          return const SockErrorEvent(
            SockErrorType.network,
            'Network error. Check your internet connection.',
          );
        default:
          return const SockErrorEvent(
            SockErrorType.unknown,
            'Unable to read device data. Please try again.',
          );
      }
    }
    return const SockErrorEvent(
      SockErrorType.unknown,
      'An unexpected error occurred.',
    );
  }
}