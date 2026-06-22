import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:final_ucp/core/network/api_client.dart';
import 'package:final_ucp/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:final_ucp/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:final_ucp/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:final_ucp/features/auth/domain/repositories/auth_repository.dart';
import 'package:final_ucp/features/auth/domain/usecases/get_current_user.dart';
import 'package:final_ucp/features/auth/domain/usecases/login.dart';
import 'package:final_ucp/features/auth/domain/usecases/logout.dart';
import 'package:final_ucp/features/auth/domain/usecases/register.dart';
import 'package:final_ucp/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:final_ucp/features/auth/presentation/bloc/auth_event.dart';
import 'package:final_ucp/features/auth/presentation/bloc/auth_state.dart';
import 'package:final_ucp/features/anemia_screening/data/datasources/mobilenet_inference_service.dart';
import 'package:final_ucp/features/anemia_screening/data/datasources/screening_config_data_source.dart';
import 'package:final_ucp/features/anemia_screening/data/datasources/screening_remote_data_source.dart';
import 'package:final_ucp/features/anemia_screening/data/datasources/xgboost_inference_service.dart';
import 'package:final_ucp/features/anemia_screening/data/repositories/screening_repository_impl.dart';
import 'package:final_ucp/features/anemia_screening/domain/repositories/screening_repository.dart';
import 'package:final_ucp/features/anemia_screening/domain/usecases/classify_image.dart';
import 'package:final_ucp/features/anemia_screening/domain/usecases/combine_screening_scores.dart';
import 'package:final_ucp/features/anemia_screening/domain/usecases/predict_from_questionnaire.dart';
import 'package:final_ucp/features/anemia_screening/domain/usecases/submit_screening_result.dart';
import 'package:final_ucp/features/anemia_screening/presentation/bloc/screening_bloc.dart';
import 'package:final_ucp/features/auth/presentation/pages/login_page.dart';
import 'package:final_ucp/features/health_facility_recommendation/data/datasources/health_facility_remote_data_source.dart';
import 'package:final_ucp/features/health_facility_recommendation/data/repositories/health_facility_repository_impl.dart';
import 'package:final_ucp/features/health_facility_recommendation/domain/repositories/health_facility_repository.dart';
import 'package:final_ucp/features/health_facility_recommendation/domain/usecases/get_nearby_health_facilities.dart';
import 'package:final_ucp/features/health_facility_recommendation/presentation/bloc/health_facility_bloc.dart';
import 'package:final_ucp/features/home/presentation/pages/home_page.dart';
import 'package:final_ucp/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:final_ucp/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:final_ucp/features/profile/domain/repositories/profile_repository.dart';
import 'package:final_ucp/features/profile/domain/usecases/get_profile.dart';
import 'package:final_ucp/features/profile/domain/usecases/update_profile.dart';
import 'package:final_ucp/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:final_ucp/features/screening_history/data/datasources/screening_history_remote_data_source.dart';
import 'package:final_ucp/features/screening_history/data/repositories/screening_history_repository_impl.dart';
import 'package:final_ucp/features/screening_history/domain/repositories/screening_history_repository.dart';
import 'package:final_ucp/features/screening_history/domain/usecases/delete_screening_history.dart';
import 'package:final_ucp/features/screening_history/domain/usecases/get_screening_history.dart';
import 'package:final_ucp/features/screening_history/domain/usecases/get_screening_history_detail.dart';
import 'package:final_ucp/features/screening_history/presentation/bloc/screening_history_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sharedPreferences = await SharedPreferences.getInstance();

  runApp(MyApp(sharedPreferences: sharedPreferences));
}

class MyApp extends StatelessWidget {
  final SharedPreferences sharedPreferences;

  const MyApp({required this.sharedPreferences, super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => ApiClient(http.Client())),
        RepositoryProvider<AuthLocalDataSource>(
          create: (_) => AuthLocalDataSourceImpl(sharedPreferences),
        ),
        RepositoryProvider<AuthRemoteDataSource>(
          create:
              (context) => AuthRemoteDataSourceImpl(context.read<ApiClient>()),
        ),
        RepositoryProvider<AuthRepository>(
          create:
              (context) => AuthRepositoryImpl(
                remoteDataSource: context.read<AuthRemoteDataSource>(),
                localDataSource: context.read<AuthLocalDataSource>(),
                apiClient: context.read<ApiClient>(),
              ),
        ),
        RepositoryProvider(
          create: (context) => Login(context.read<AuthRepository>()),
        ),
        RepositoryProvider(
          create: (context) => Register(context.read<AuthRepository>()),
        ),
        RepositoryProvider(
          create: (context) => Logout(context.read<AuthRepository>()),
        ),
        RepositoryProvider(
          create: (context) => GetCurrentUser(context.read<AuthRepository>()),
        ),
        RepositoryProvider<HealthFacilityRemoteDataSource>(
          create:
              (context) =>
                  HealthFacilityRemoteDataSourceImpl(context.read<ApiClient>()),
        ),
        RepositoryProvider<HealthFacilityRepository>(
          create:
              (context) => HealthFacilityRepositoryImpl(
                context.read<HealthFacilityRemoteDataSource>(),
              ),
        ),
        RepositoryProvider(
          create:
              (context) => GetNearbyHealthFacilities(
                context.read<HealthFacilityRepository>(),
              ),
        ),
        RepositoryProvider<MobilenetInferenceService>(
          create: (_) => MobilenetInferenceServiceImpl(),
        ),
        RepositoryProvider<XgboostInferenceService>(
          create: (_) => XgboostInferenceServiceImpl(),
        ),
        RepositoryProvider<ScreeningConfigDataSource>(
          create: (_) => ScreeningConfigAssetDataSource(),
        ),
        RepositoryProvider<ScreeningRemoteDataSource>(
          create:
              (context) =>
                  ScreeningRemoteDataSourceImpl(context.read<ApiClient>()),
        ),
        RepositoryProvider<ScreeningRepository>(
          create:
              (context) => ScreeningRepositoryImpl(
                mobilenetService: context.read<MobilenetInferenceService>(),
                xgboostService: context.read<XgboostInferenceService>(),
                remoteDataSource: context.read<ScreeningRemoteDataSource>(),
                configDataSource: context.read<ScreeningConfigDataSource>(),
              ),
        ),
        RepositoryProvider(
          create:
              (context) => ClassifyImage(context.read<ScreeningRepository>()),
        ),
        RepositoryProvider(
          create:
              (context) =>
                  PredictFromQuestionnaire(context.read<ScreeningRepository>()),
        ),
        RepositoryProvider(
          create:
              (context) =>
                  CombineScreeningScores(context.read<ScreeningRepository>()),
        ),
        RepositoryProvider(
          create:
              (context) =>
                  SubmitScreeningResult(context.read<ScreeningRepository>()),
        ),
        RepositoryProvider<ScreeningHistoryRemoteDataSource>(
          create:
              (context) => ScreeningHistoryRemoteDataSourceImpl(
                context.read<ApiClient>(),
              ),
        ),
        RepositoryProvider<ScreeningHistoryRepository>(
          create:
              (context) => ScreeningHistoryRepositoryImpl(
                context.read<ScreeningHistoryRemoteDataSource>(),
              ),
        ),
        RepositoryProvider(
          create:
              (context) => GetScreeningHistory(
                context.read<ScreeningHistoryRepository>(),
              ),
        ),
        RepositoryProvider(
          create:
              (context) => GetScreeningHistoryDetail(
                context.read<ScreeningHistoryRepository>(),
              ),
        ),
        RepositoryProvider(
          create:
              (context) => DeleteScreeningHistory(
                context.read<ScreeningHistoryRepository>(),
              ),
        ),
        RepositoryProvider<ProfileRemoteDataSource>(
          create:
              (context) =>
                  ProfileRemoteDataSourceImpl(context.read<ApiClient>()),
        ),
        RepositoryProvider<ProfileRepository>(
          create:
              (context) => ProfileRepositoryImpl(
                context.read<ProfileRemoteDataSource>(),
              ),
        ),
        RepositoryProvider(
          create: (context) => GetProfile(context.read<ProfileRepository>()),
        ),
        RepositoryProvider(
          create: (context) => UpdateProfile(context.read<ProfileRepository>()),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create:
                (context) => AuthBloc(
                  login: context.read<Login>(),
                  register: context.read<Register>(),
                  logout: context.read<Logout>(),
                  getCurrentUser: context.read<GetCurrentUser>(),
                )..add(const AppStarted()),
          ),
          BlocProvider(
            create:
                (context) => HealthFacilityBloc(
                  getNearbyHealthFacilities:
                      context.read<GetNearbyHealthFacilities>(),
                ),
          ),
          BlocProvider(
            create:
                (context) => ScreeningBloc(
                  classifyImage: context.read<ClassifyImage>(),
                  predictFromQuestionnaire:
                      context.read<PredictFromQuestionnaire>(),
                  combineScreeningScores:
                      context.read<CombineScreeningScores>(),
                  submitScreeningResult: context.read<SubmitScreeningResult>(),
                ),
          ),
          BlocProvider(
            create:
                (context) => ScreeningHistoryBloc(
                  getScreeningHistory: context.read<GetScreeningHistory>(),
                  getScreeningHistoryDetail:
                      context.read<GetScreeningHistoryDetail>(),
                  deleteScreeningHistory:
                      context.read<DeleteScreeningHistory>(),
                ),
          ),
          BlocProvider(
            create:
                (context) => ProfileBloc(
                  getProfile: context.read<GetProfile>(),
                  updateProfile: context.read<UpdateProfile>(),
                ),
          ),
        ],
        child: MaterialApp(
          title: 'Screening Anemia',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
            useMaterial3: true,
          ),
          home: const AuthGate(),
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthFailure) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        } else if (state is Unauthenticated && state.message != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message!)));
        }
      },
      builder: (context, state) {
        return switch (state) {
          AuthInitial() || AuthLoading() => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
          Authenticated() => const HomePage(),
          Unauthenticated() ||
          AuthFailure() ||
          RegistrationSuccess() => const LoginPage(),
        };
      },
    );
  }
}
