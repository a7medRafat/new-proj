abstract class Connection {
  Connection._();
  static const base = 'rental.dev.tqnia.me';
  static const baseURL = 'https://$base/';
  static const apiURL = '${baseURL}public/customer/';
}

class AppConstants {
  static const String APP_NAME = 'Wheelz.';
  static const String THEME = 'theme';

  // static List<LanguageModel> languages = [
  //   LanguageModel(
  //       imageUrl: '',
  //       languageName: 'Arabic',
  //       countryCode: 'EG',
  //       languageCode: 'ar'),
  //   LanguageModel(
  //       imageUrl: '',
  //       languageName: 'English',
  //       countryCode: 'US',
  //       languageCode: 'en'),
  // ];
}
