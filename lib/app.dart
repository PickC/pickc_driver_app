import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/bloc/language/language_cubit.dart';
import 'core/bloc/language/language_state.dart';
import 'core/network/api_client.dart';
import 'core/repositories/lookup_repository.dart';
import 'core/services/booking_signalr_service.dart';
import 'core/services/signalr_service.dart';
import 'core/services/storage_service.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_router.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/accounts/data/repositories/accounts_repository.dart';
import 'features/billing/data/repositories/billing_repository.dart';
import 'features/booking/data/repositories/booking_repository.dart';
import 'features/booking/presentation/bloc/booking_bloc.dart';
import 'features/driver/data/repositories/driver_repository.dart';
import 'features/home/presentation/bloc/home_bloc.dart';
import 'features/trip/data/repositories/trip_repository.dart';
import 'features/trip/presentation/bloc/trip_bloc.dart';

class PickCDriverApp extends StatelessWidget {
  const PickCDriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storageService = StorageService();
    final apiClient = ApiClient(storageService: storageService);

    final authRepository =
        AuthRepository(apiClient: apiClient, storageService: storageService);
    final driverRepository = DriverRepository(apiClient: apiClient);
    final bookingRepository = BookingRepository(apiClient: apiClient);
    final tripRepository = TripRepository(apiClient: apiClient);
    final accountsRepository = AccountsRepository(apiClient: apiClient);
    final billingRepository = BillingRepository(apiClient: apiClient);
    final lookupRepository = LookupRepository(apiClient: apiClient);
    final signalRService = SignalRService(storageService: storageService);
    final bookingSignalRService =
        BookingSignalRService(storageService: storageService);

    return BlocProvider(
      create: (_) => LanguageCubit()..loadSaved(),
      child: MultiRepositoryProvider(
        providers: [
          RepositoryProvider.value(value: storageService),
          RepositoryProvider.value(value: authRepository),
          RepositoryProvider.value(value: driverRepository),
          RepositoryProvider.value(value: bookingRepository),
          RepositoryProvider.value(value: tripRepository),
          RepositoryProvider.value(value: accountsRepository),
          RepositoryProvider.value(value: billingRepository),
          RepositoryProvider.value(value: lookupRepository),
          RepositoryProvider.value(value: bookingSignalRService),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => AuthBloc(authRepository: authRepository)
                ..add(const AuthCheckRequested()),
            ),
            BlocProvider(
              create: (_) => HomeBloc(
                driverRepository: driverRepository,
                bookingRepository: bookingRepository,
                storageService: storageService,
              ),
            ),
            BlocProvider(
              create: (_) => BookingBloc(
                bookingRepository: bookingRepository,
                signalRService: bookingSignalRService,
              ),
            ),
            BlocProvider(
              create: (_) => TripBloc(
                tripRepository: tripRepository,
                signalR: signalRService,
                storageService: storageService,
              ),
            ),
          ],
          // BlocBuilder on LanguageCubit rebuilds MaterialApp with the new
          // locale — this triggers a full widget tree rebuild, so every .tr
          // call across the entire app instantly reflects the new language.
          child: BlocBuilder<LanguageCubit, LanguageState>(
            builder: (context, langState) {
              return MaterialApp.router(
                title: 'PickC Driver',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.darkTheme,
                routerConfig: appRouter,
                locale: langState.locale,
                supportedLocales: const [
                  Locale('en', 'US'),
                  Locale('hi', 'IN'),
                  Locale('te', 'IN'),
                ],
                localizationsDelegates: const [
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
