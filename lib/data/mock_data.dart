import '../models/form.dart';
import '../models/user.dart';

class MockData {
  static const guestUser = User(
    idUser: 'dev-guest-001',
    email: 'visitante@prefeitura.local',
    name: 'Visitante (Dev)',
    cpf: '000.000.000-00',
    active: true,
    createdAt: '2026-01-01T00:00:00.000Z',
    updatedAt: '2026-01-01T00:00:00.000Z',
    roleId: null,
  );

  static const mockToken = 'dev-mock-token';

  static final formSummaries = [
    FormSummary(
      idForm: 'form-001',
      title: 'Pesquisa de Satisfação',
      description: 'Avalie os serviços da prefeitura na sua região.',
      updatedAt: '2026-06-15T10:00:00.000Z',
    ),
    FormSummary(
      idForm: 'form-002',
      title: 'Demandas da Comunidade',
      description: 'Informe as principais necessidades do seu bairro.',
      updatedAt: '2026-06-20T14:30:00.000Z',
    ),
    FormSummary(
      idForm: 'form-003',
      title: 'Saúde Pública',
      description: 'Questionário sobre atendimento nas unidades de saúde.',
      updatedAt: '2026-06-25T09:00:00.000Z',
    ),
  ];

  static FormDetail formDetail(String formId) {
    final summary = formSummaries.firstWhere(
      (f) => f.idForm == formId,
      orElse: () => formSummaries.first,
    );

    return FormDetail(
      idForm: summary.idForm,
      title: summary.title,
      description: summary.description,
      questions: _questionsFor(summary.idForm),
    );
  }

  static List<Question> _questionsFor(String formId) {
    switch (formId) {
      case 'form-002':
        return const [
          Question(
            idQuestion: 'q-201',
            text: 'Qual o principal problema do seu bairro?',
            type: 'MULTIPLE_CHOICE',
            options: [
              QuestionOption(idOption: 'o-1', text: 'Iluminação pública'),
              QuestionOption(idOption: 'o-2', text: 'Asfalto e vias'),
              QuestionOption(idOption: 'o-3', text: 'Segurança'),
              QuestionOption(idOption: 'o-4', text: 'Saúde'),
            ],
          ),
          Question(
            idQuestion: 'q-202',
            text: 'Você participou de alguma audiência pública?',
            type: 'MULTIPLE_CHOICE',
            options: [
              QuestionOption(idOption: 'o-5', text: 'Sim'),
              QuestionOption(idOption: 'o-6', text: 'Não'),
              QuestionOption(idOption: 'o-7', text: 'Não sabia que existia'),
            ],
          ),
        ];
      case 'form-003':
        return const [
          Question(
            idQuestion: 'q-301',
            text: 'Como avalia o atendimento na UBS mais próxima?',
            type: 'MULTIPLE_CHOICE',
            options: [
              QuestionOption(idOption: 'o-8', text: 'Excelente'),
              QuestionOption(idOption: 'o-9', text: 'Bom'),
              QuestionOption(idOption: 'o-10', text: 'Regular'),
              QuestionOption(idOption: 'o-11', text: 'Ruim'),
            ],
          ),
        ];
      default:
        return const [
          Question(
            idQuestion: 'q-101',
            text: 'Como você avalia os serviços da prefeitura?',
            type: 'MULTIPLE_CHOICE',
            options: [
              QuestionOption(idOption: 'o-a', text: 'Muito satisfeito'),
              QuestionOption(idOption: 'o-b', text: 'Satisfeito'),
              QuestionOption(idOption: 'o-c', text: 'Insatisfeito'),
              QuestionOption(idOption: 'o-d', text: 'Muito insatisfeito'),
            ],
          ),
          Question(
            idQuestion: 'q-102',
            text: 'Você recomendaria o app Voz do Povo?',
            type: 'MULTIPLE_CHOICE',
            options: [
              QuestionOption(idOption: 'o-e', text: 'Sim'),
              QuestionOption(idOption: 'o-f', text: 'Não'),
              QuestionOption(idOption: 'o-g', text: 'Talvez'),
            ],
          ),
        ];
    }
  }
}
