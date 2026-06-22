import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';
import 'package:final_ucp/features/anemia_screening/presentation/bloc/screening_bloc.dart';
import 'package:final_ucp/features/anemia_screening/presentation/bloc/screening_event.dart';
import 'package:final_ucp/features/anemia_screening/presentation/bloc/screening_state.dart';
import 'package:final_ucp/features/anemia_screening/presentation/pages/screening_result_page.dart';

class QuestionnaireItem {
  final String id;
  final String question;
  final List<String> options;

  const QuestionnaireItem({
    required this.id,
    required this.question,
    required this.options,
  });
}

class QuestionnairePage extends StatefulWidget {
  const QuestionnairePage({super.key});

  @override
  State<QuestionnairePage> createState() => _QuestionnairePageState();
}

class _QuestionnairePageState extends State<QuestionnairePage> {
  final List<QuestionnaireItem> _questions = const [
    QuestionnaireItem(
      id: 'meat_intake',
      question: 'Seberapa sering Anda mengonsumsi daging merah?',
      options: ['Tidak pernah', '1-2 kali/minggu', '3-4 kali/minggu', 'Setiap hari'],
    ),
    QuestionnaireItem(
      id: 'green_veg',
      question: 'Seberapa sering Anda mengonsumsi sayuran hijau?',
      options: ['Tidak pernah', '1-2 kali/minggu', '3-4 kali/minggu', 'Setiap hari'],
    ),
    QuestionnaireItem(
      id: 'vitamin_c',
      question: 'Seberapa sering Anda mengonsumsi buah-buahan (vitamin C)?',
      options: ['Tidak pernah', '1-2 kali/minggu', '3-4 kali/minggu', 'Setiap hari'],
    ),
    QuestionnaireItem(
      id: 'menstruation',
      question: 'Apakah Anda mengalami menstruasi berlebihan?',
      options: ['Tidak', 'Kadang', 'Sering', 'Sangat sering'],
    ),
    QuestionnaireItem(
      id: 'fatigue',
      question: 'Seberapa sering Anda merasa lelah/lesu?',
      options: ['Jarang', 'Kadang', 'Sering', 'Sangat sering'],
    ),
  ];

  final Map<String, int> _answers = {};

  void _onOptionSelected(String questionId, int value) {
    setState(() {
      _answers[questionId] = value;
    });
  }

  bool get _isComplete => _answers.length == _questions.length;

  void _onSubmit() {
    if (!_isComplete) return;

    final answers = _answers.entries
        .map((entry) => QuestionnaireAnswer(
              questionId: entry.key,
              value: entry.value,
            ))
        .toList();

    context.read<ScreeningBloc>().add(
          ScreeningQuestionnaireSubmitted(answers: answers),
        );
  }

  void _navigateToResult() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const ScreeningResultPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kuesioner Gizi'),
      ),
      body: BlocConsumer<ScreeningBloc, ScreeningState>(
        listener: (context, state) {
          if (state.status == ScreeningStatus.questionnaireAnswered) {
            _navigateToResult();
          } else if (state.status == ScreeningStatus.error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage ?? 'Terjadi kesalahan')),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state.status == ScreeningStatus.loading;

          return Stack(
            children: [
              ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _questions.length + 1,
                itemBuilder: (context, index) {
                  if (index == _questions.length) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: ElevatedButton(
                        onPressed: (isLoading || !_isComplete) ? null : _onSubmit,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text('Lihat Hasil Skrining'),
                      ),
                    );
                  }

                  final question = _questions[index];
                  final selectedValue = _answers[question.id];

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${index + 1}. ${question.question}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...question.options.asMap().entries.map((entry) {
                            return RadioListTile<int>(
                              title: Text(entry.value),
                              value: entry.key,
                              groupValue: selectedValue,
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              onChanged: (value) {
                                if (value != null) {
                                  _onOptionSelected(question.id, value);
                                }
                              },
                            );
                          }),
                        ],
                      ),
                    ),
                  );
                },
              ),
              if (isLoading)
                Container(
                  color: Colors.black38,
                  child: const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text(
                          'Menghitung skor kuesioner...',
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
