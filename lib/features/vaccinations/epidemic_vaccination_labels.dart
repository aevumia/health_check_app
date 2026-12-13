
class EpidemicVaccinationLabels {
  EpidemicVaccinationLabels._();

  static const Map<String, String> _labels = {
    // Профессиональные факторы
    'occupational': 'Профессиональные факторы',
    'occupational.professions': 'Профессия',
    'occupational.activities': 'Виды деятельности',
    'occupational.activities.animal_handling':
        'Контакт с животными',
    'occupational.activities.blood_contact':
        'Контакт с кровью',
    'occupational.activities.patient_contact':
        'Контакт с пациентами',

    // Медицинские факторы
    'medical_risk_factors': 'Медицинские факторы риска',
    'medical_risk_factors.diabetes': 'Сахарный диабет',
    'medical_risk_factors.immunodeficiency': 'Иммунодефицит',
    'medical_risk_factors.asplenia': 'Отсутствие селезёнки',
    'medical_risk_factors.chronic_disease':
        'Хроническое заболевание',

    // Контакты и поездки
    'travel': 'Поездки',
    'travel.countries': 'Посещение других стран',
    'travel.yellow_fever_area':
        'Посещение территории распространения жёлтой лихорадки',
    'contacts': 'Контакты',
    'contacts.measles': 'Контакт с больным корью',

    // Географические факторы
    'regional': 'Региональные факторы',
    'regional.endemic_area': 'Проживание в эндемичном регионе',

    // Профессиональные группы
    'veterinarian': 'Ветеринар',
    'medical_worker': 'Медицинский работник',
    'laboratory_worker': 'Сотрудник лаборатории',
    'professional': 'Профессиональная деятельность',

    // Виды контакта
    'animal_handling': 'Работа с животными',
    'wild_animals': 'Контакт с дикими животными',
    'wild_animal_contact': 'Контакт с дикими животными',
    'rodents': 'Контакт с грызунами',
    'tick_bites': 'Укусы клещей',

    // Дополнительные эпидемиологические факторы
    'activities': 'Виды деятельности',
    'regional_exposure':
        'Пребывание на территории эпидемиологического риска',
    'outdoor activities forest':
        'Работы на открытом воздухе и в лесной местности',

    // Уточнение профессиональных факторов
    'profession_requires_activity_review':
        'Необходимо уточнить характер профессиональной деятельности',

    // Логические значения
    'true': 'Да',
    'false': 'Нет',
  };

  static String translate(String value) {
    final normalized = value.trim();

    if (normalized.isEmpty) return normalized;

    // Сначала проверяем полное совпадение.
    final exact = _labels[normalized];

    if (exact != null) return exact;

    // Затем пробуем разобрать составной идентификатор.
    if (normalized.contains('.')) {
      final parts = normalized.split('.');
      final translatedParts = <String>[];

      for (final part in parts) {
        final translated = _labels[part];

        if (translated == null) {
          return 'Требуется уточнение специалистом';
        }

        translatedParts.add(translated);
      }

      return translatedParts.join(' → ');
    }

    // Не показываем неизвестные технические идентификаторы.
    final isTechnicalIdentifier = RegExp(
      r'^[a-z0-9_]+$',
    ).hasMatch(normalized);

    if (isTechnicalIdentifier) {
      return 'Требуется уточнение специалистом';
    }

    // Обычный текст оставляем без изменений.
    return normalized;
  }

  static List<String> translateList(List<String> values) {
    return values
        .map(translate)
        .where((value) => value.isNotEmpty)
        .toList();
  }
}
