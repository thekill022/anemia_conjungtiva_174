import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_ucp/features/anemia_screening/domain/usecases/classify_image.dart';
import 'package:final_ucp/features/anemia_screening/domain/usecases/combine_screening_scores.dart';
import 'package:final_ucp/features/anemia_screening/domain/usecases/predict_from_questionnaire.dart';
import 'package:final_ucp/features/anemia_screening/domain/usecases/submit_screening_result.dart';
import 'package:final_ucp/features/anemia_screening/presentation/bloc/screening_event.dart';
import 'package:final_ucp/features/anemia_screening/presentation/bloc/screening_state.dart';

class ScreeningBloc extends Bloc<ScreeningEvent, ScreeningState> {
  final ClassifyImage classifyImage;
  final PredictFromQuestionnaire predictFromQuestionnaire;
  final CombineScreeningScores combineScreeningScores;
  final SubmitScreeningResult submitScreeningResult;

  ScreeningBloc({
    required this.classifyImage,
    required this.predictFromQuestionnaire,
    required this.combineScreeningScores,
    required this.submitScreeningResult,
  }) : super(const ScreeningState()) {
    on<ScreeningStarted>(_onStarted);
    on<ScreeningImageCaptured>(_onImageCaptured);
    on<ScreeningQuestionnaireSubmitted>(_onQuestionnaireSubmitted);
    on<ScreeningComputeRequested>(_onComputeRequested);
    on<ScreeningResultSubmitted>(_onResultSubmitted);
  }

  void _onStarted(
    ScreeningStarted event,
    Emitter<ScreeningState> emit,
  ) {
    emit(const ScreeningState());
  }

  Future<void> _onImageCaptured(
    ScreeningImageCaptured event,
    Emitter<ScreeningState> emit,
  ) async {
    emit(state.copyWith(status: ScreeningStatus.loading));

    final result = await classifyImage(
      ClassifyImageParams(imagePath: event.imagePath),
    );

    await result.fold(
      (failure) async => emit(state.copyWith(
        status: ScreeningStatus.error,
        errorMessage: failure.message,
      )),
      (score) async {
        emit(state.copyWith(
          status: ScreeningStatus.imageCaptured,
          imagePath: event.imagePath,
          imageScore: score,
        ));
        // If the questionnaire is already answered, compute the final result
        // automatically so the result page doesn't have to wait.
        if (state.questionnaireScore != null) {
          await _computeFinalScore(emit);
        }
      },
    );
  }

  Future<void> _onQuestionnaireSubmitted(
    ScreeningQuestionnaireSubmitted event,
    Emitter<ScreeningState> emit,
  ) async {
    emit(state.copyWith(status: ScreeningStatus.loading));

    final result = await predictFromQuestionnaire(
      PredictFromQuestionnaireParams(answers: event.answers),
    );

    await result.fold(
      (failure) async => emit(state.copyWith(
        status: ScreeningStatus.error,
        errorMessage: failure.message,
      )),
      (score) async {
        emit(state.copyWith(
          status: ScreeningStatus.questionnaireAnswered,
          answers: event.answers,
          questionnaireScore: score,
        ));
        // If the image score is already available, compute the final result
        // automatically so the result page doesn't have to wait.
        if (state.imageScore != null) {
          await _computeFinalScore(emit);
        }
      },
    );
  }

  Future<void> _onComputeRequested(
    ScreeningComputeRequested event,
    Emitter<ScreeningState> emit,
  ) async {
    await _computeFinalScore(emit);
  }

  Future<void> _computeFinalScore(Emitter<ScreeningState> emit) async {
    if (state.imageScore == null || state.questionnaireScore == null) {
      emit(state.copyWith(
        status: ScreeningStatus.error,
        errorMessage: 'Skor citra atau kuesioner belum tersedia',
      ));
      return;
    }

    emit(state.copyWith(status: ScreeningStatus.loading));

    final result = await combineScreeningScores(
      CombineScreeningScoresParams(
        imageScore: state.imageScore!,
        questionnaireScore: state.questionnaireScore!,
        answers: state.answers,
        imagePath: state.imagePath,
      ),
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: ScreeningStatus.error,
        errorMessage: failure.message,
      )),
      (screeningResult) => emit(state.copyWith(
        status: ScreeningStatus.resultLoaded,
        result: screeningResult,
      )),
    );
  }

  Future<void> _onResultSubmitted(
    ScreeningResultSubmitted event,
    Emitter<ScreeningState> emit,
  ) async {
    if (state.result == null) {
      emit(state.copyWith(
        status: ScreeningStatus.error,
        errorMessage: 'Tidak ada hasil skrining untuk disimpan',
      ));
      return;
    }

    emit(state.copyWith(status: ScreeningStatus.loading));

    final result = await submitScreeningResult(state.result!);

    result.fold(
      (failure) => emit(state.copyWith(
        status: ScreeningStatus.error,
        errorMessage: failure.message,
      )),
      (_) => emit(state.copyWith(status: ScreeningStatus.submitted)),
    );
  }
}
