import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/network/api_client.dart';
import 'core/repositories/lookup_repository.dart';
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
    final signalRService = SignalRService();

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: storageService),
        RepositoryProvider.value(value: authRepository),
        RepositoryProvider.value(value: driverRepository),
        RepositoryProvider.value(value: bookingRepository),
        RepositoryProvider.value(value: tripRepository),
        RepositoryProvider.value(value: accountsRepository),
        RepositoryProvider.value(value: billingRepository),
        RepositoryProvider.value(value: lookupRepository),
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
            create: (_) =>
                BookingBloc(bookingRepository: bookingRepository),
          ),
          BlocProvider(
            create: (_) => TripBloc(
              tripRepository: tripRepository,
              signalR: signalRService,
              storageService: storageService,
            ),
          ),
        ],
        child: MaterialApp.router(
          title: 'PickC Driver',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          routerConfig: appRouter,
        ),
      ),
    );
  }
}
