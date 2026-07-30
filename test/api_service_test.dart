import 'package:flutter_test/flutter_test.dart';
import 'package:paranavai_sem_dor/models/form.dart';
import 'package:paranavai_sem_dor/services/api_service.dart';

void main() {
  test('checkbox usa values com texto das opções', () {
    final questions = [
      const Question(
        idQuestion: 'q5_tratamento_esp',
        formQuestionId: 'form-q5',
        text: 'Tratamentos',
        type: 'CHECKBOXES',
        allowMultiple: true,
        options: [
          QuestionOption(idOption: 'opt-1', text: 'Infiltrações locais'),
          QuestionOption(idOption: 'opt-2', text: 'Terapias alternativas'),
          QuestionOption(
            idOption: 'opt-3',
            text: 'Acompanhamento psicológico',
          ),
        ],
      ),
    ];

    final payload = buildFormResponsePayload({
      'q5_tratamento_esp': 'opt-1, opt-2, opt-3',
    }, questions: questions);

    expect(payload, [
      {
        'questionId': 'q5_tratamento_esp',
        'values': [
          'Infiltrações locais',
          'Terapias alternativas',
          'Acompanhamento psicológico',
        ],
      },
    ]);
  });

  test('múltipla escolha usa value com texto da opção', () {
    final questions = [
      const Question(
        idQuestion: 'q1_tempo_dor',
        text: 'Tempo de dor',
        type: 'MULTIPLE_CHOICE',
        options: [
          QuestionOption(idOption: 'o1', text: '6 meses a 1 ano'),
          QuestionOption(idOption: 'o2', text: 'Mais de 1 ano'),
        ],
      ),
    ];

    final payload = buildFormResponsePayload({
      'q1_tempo_dor': 'o1',
    }, questions: questions);

    expect(payload, [
      {
        'questionId': 'q1_tempo_dor',
        'value': '6 meses a 1 ano',
      },
    ]);
  });
}
