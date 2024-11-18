import 'package:chucker_flutter/chucker_flutter.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:jai/core/const.dart';
import 'package:jai/core/theme/light_theme.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/core/utils/notification_helper.dart';
import 'package:jai/cubit/auth/auth_cubit.dart';
import 'package:jai/cubit/branches/branches_cubit.dart';
import 'package:jai/cubit/cars/cars_cubit.dart';
import 'package:jai/cubit/cart/cart_cubit.dart';
import 'package:jai/cubit/favourite_locations/favourite_locations_cubit.dart';
import 'package:jai/cubit/general/general_cubit.dart';
import 'package:jai/cubit/location/location_cubit.dart';
import 'package:jai/cubit/meals/meals_cubit.dart';
import 'package:jai/cubit/notification/notifications_cubit.dart';
import 'package:jai/cubit/orders/orders_cubit.dart';
import 'package:jai/cubit/reservations/reservations_cubit.dart';
import 'package:jai/features/screens/splash/splash_screen.dart';
import 'package:jai/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await EasyLocalization.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  debugInvertOversizedImages = true;
  runApp(EasyLocalization(
    supportedLocales: const [Locale('en'), Locale('ar')],
    path: 'assets/languages',
    fallbackLocale: const Locale('en'),
    useOnlyLangCode: true,
    // startLocale: const Locale('ar'),
    child: MultiBlocProvider(
      providers: [
        BlocProvider<LocationCubit>(
            lazy: true, create: (BuildContext context) => LocationCubit()),
        BlocProvider<AuthCubit>(
            lazy: true, create: (BuildContext context) => AuthCubit()),
        BlocProvider<GeneralCubit>(
            lazy: true, create: (BuildContext context) => GeneralCubit()),
        BlocProvider<BranchesCubit>(
            lazy: true, create: (BuildContext context) => BranchesCubit()),
        BlocProvider<MealsCubit>(
            lazy: true, create: (BuildContext context) => MealsCubit()),
        BlocProvider<FavouriteLocationsCubit>(
            lazy: true,
            create: (BuildContext context) => FavouriteLocationsCubit()),
        BlocProvider<CartCubit>(
            lazy: true, create: (BuildContext context) => CartCubit()),
        BlocProvider(
          lazy: true,
          create: (context) => CarsCubit(),
        ),
        BlocProvider<OrdersCubit>(
            lazy: true, create: (BuildContext context) => OrdersCubit()),
        BlocProvider<ReservationsCubit>(
            lazy: true, create: (BuildContext context) => ReservationsCubit()),
        BlocProvider<NotificationsCubit>(
            lazy: true, create: (BuildContext context) => NotificationsCubit()),
        // BlocProvider<PaymentsCubit>(
        //     create: (BuildContext context) => PaymentsCubit()),
      ],
      child: const MyApp(),
    ),
  ));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    NotificationHelper(context);
  }

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    AppConstants.LANGUAGE = context.locale.languageCode;

    return ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return MaterialApp(
            // darkTheme: darkTheme(),
            title: AppConstants.APP_NAME,
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            theme: LightAppTheme.get(),
            debugShowCheckedModeBanner: false,
            navigatorObservers: [ChuckerFlutter.navigatorObserver],
            themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
            home: const SplashScreen(),
          );
        });
  }
}
