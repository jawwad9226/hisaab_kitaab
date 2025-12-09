// Platform-specific database service import
// ignore: avoid_web_libraries_in_flutter
export 'package:hisaab_kitaab/services/database_service_mobile.dart'
    if (dart.library.html) 'package:hisaab_kitaab/services/database_service_web.dart';
