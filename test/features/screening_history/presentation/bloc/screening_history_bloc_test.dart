import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';
import 'package:final_ucp/features/screening_history/domain/entities/screening_history_entity.dart';
import 'package:final_ucp/features/screening_history/domain/usecases/delete_screening_history.dart';
import 'package:final_ucp/features/screening_history/domain/usecases/get_screening_history.dart';
import 'package:final_ucp/features/screening_history/domain/usecases/get_screening_history_detail.dart';
import 'package:final_ucp/features/screening_history/presentation/bloc/screening_history_bloc.dart';
import 'package:final_ucp/features/screening_history/presentation/bloc/screening_history_event.dart';
import 'package:final_ucp/features/screening_history/presentation/bloc/screening_history_state.dart';
import 'package:mocktail/mocktail.dart';

class MockGetScreeningHistory extends Mock implements GetScreeningHistory {}

class MockGetScreeningHistoryDetail extends Mock
    implements GetScreeningHistoryDetail {}

class MockDeleteScreeningHistory extends Mock
    implements DeleteScreeningHistory {}

void main() {
  late ScreeningHistoryBloc bloc;
  late MockGetScreeningHistory mockGetHistory;
  late MockGetScreeningHistoryDetail mockGetDetail;
  late MockDeleteScreeningHistory mockDeleteHistory;

  final tHistory = [
    ScreeningHistoryEntity(
      id: '1',
      finalScore: 0.25,
      riskLevel: RiskLevel.low,
      createdAt: DateTime(2026, 6, 20),
    ),
  ];

  const tDetail = ScreeningResultEntity(
    id: '1',
    eyeScore: 0.3,
    questionnaireScore: 0.2,
    finalScore: 0.25,
    riskLevel: RiskLevel.low,
    answers: [],
  );

  setUp(() {
    mockGetHistory = MockGetScreeningHistory();
    mockGetDetail = MockGetScreeningHistoryDetail();
    mockDeleteHistory = MockDeleteScreeningHistory();

    bloc = ScreeningHistoryBloc(
      getScreeningHistory: mockGetHistory,
      getScreeningHistoryDetail: mockGetDetail,
      deleteScreeningHistory: mockDeleteHistory,
    );
  });

  tearDown(() => bloc.close());

  group('FetchScreeningHistoryRequested', () {
    blocTest<ScreeningHistoryBloc, ScreeningHistoryState>(
      'emits [ScreeningHistoryLoading, ScreeningHistoryLoaded] when fetch succeeds',
      setUp: () {
        when(
          () => mockGetHistory(
            const GetScreeningHistoryParams(page: 1, limit: 10),
          ),
        ).thenAnswer((_) async => Right(tHistory));
      },
      build: () => bloc,
      act: (bloc) => bloc.add(const FetchScreeningHistoryRequested()),
      expect:
          () => [
            ScreeningHistoryLoading(),
            ScreeningHistoryLoaded(history: tHistory, hasReachedMax: true),
          ],
    );

    blocTest<ScreeningHistoryBloc, ScreeningHistoryState>(
      'emits [ScreeningHistoryLoading, ScreeningHistoryError] when fetch fails',
      setUp: () {
        when(
          () => mockGetHistory(
            const GetScreeningHistoryParams(page: 1, limit: 10),
          ),
        ).thenAnswer((_) async => const Left(NetworkFailure('Network error')));
      },
      build: () => bloc,
      act: (bloc) => bloc.add(const FetchScreeningHistoryRequested()),
      expect:
          () => [
            ScreeningHistoryLoading(),
            const ScreeningHistoryError('Network error'),
          ],
    );
  });

  group('FetchScreeningHistoryDetailRequested', () {
    blocTest<ScreeningHistoryBloc, ScreeningHistoryState>(
      'emits [ScreeningHistoryLoading, ScreeningHistoryDetailLoaded] when fetch succeeds',
      setUp: () {
        when(
          () => mockGetDetail(const GetScreeningHistoryDetailParams(id: '1')),
        ).thenAnswer((_) async => const Right(tDetail));
      },
      build: () => bloc,
      act:
          (bloc) =>
              bloc.add(const FetchScreeningHistoryDetailRequested(id: '1')),
      expect:
          () => [
            ScreeningHistoryLoading(),
            const ScreeningHistoryDetailLoaded(detail: tDetail),
          ],
    );
  });
}
