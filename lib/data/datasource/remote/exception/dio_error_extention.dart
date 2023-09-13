import 'package:easy_localization/easy_localization.dart';

String readableError(e) {
  if (e is Map<String, dynamic>) {
    if (e['errors'] != null && e['errors'] is List) {
      return '${e['errors'].first.first}';
    }
    if ((e['code'] != null && e['code'] != 200) && e['message'] != null) {
      return '${e['message']}';
    }
    if (e.values.first is List) {
      return '${e.values.first.first}';
    }
    return '${e.values.first}';
  }
  // IDK what the wrong is this. so something weird happened;
  return tr('something_wrong');
}
