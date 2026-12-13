
class EpidemicRiskOption {
  final String value;
  final String label;

  const EpidemicRiskOption({
    required this.value,
    required this.label,
  });
}

class EpidemicRiskOptions {
  static const professions = <EpidemicRiskOption>[
    EpidemicRiskOption(value: 'veterinarian', label: 'Ветеринарный специалист'),
    EpidemicRiskOption(value: 'livestock_worker', label: 'Работник животноводства'),
    EpidemicRiskOption(value: 'forestry_worker', label: 'Работник лесного хозяйства'),
    EpidemicRiskOption(value: 'hunter', label: 'Охотник'),
    EpidemicRiskOption(value: 'wildlife_trapper', label: 'Специалист по отлову диких животных'),
    EpidemicRiskOption(value: 'sewer_worker', label: 'Работник канализационных служб'),
    EpidemicRiskOption(value: 'healthcare_worker', label: 'Медицинский работник'),
    EpidemicRiskOption(value: 'laboratory_worker', label: 'Лабораторный работник'),
    EpidemicRiskOption(value: 'agriculture_worker', label: 'Работник сельского хозяйства'),
    EpidemicRiskOption(value: 'food_service_worker', label: 'Работник пищевого производства'),
    EpidemicRiskOption(value: 'childcare_worker', label: 'Работник детского учреждения'),
    EpidemicRiskOption(value: 'construction_worker', label: 'Строитель'),
    EpidemicRiskOption(value: 'other', label: 'Другая профессия'),
  ];

  static const occupationalActivities = <EpidemicRiskOption>[
    EpidemicRiskOption(value: 'animal_handling', label: 'Работа с животными'),
    EpidemicRiskOption(value: 'livestock_handling', label: 'Работа с сельскохозяйственными животными'),
    EpidemicRiskOption(value: 'animal_slaughter', label: 'Убой животных'),
    EpidemicRiskOption(value: 'hide_processing', label: 'Обработка шкур и шерсти'),
    EpidemicRiskOption(value: 'animal_carcass_disposal', label: 'Утилизация туш животных'),
    EpidemicRiskOption(value: 'wild_animal_contact', label: 'Контакт с дикими животными'),
    EpidemicRiskOption(value: 'rodent_control', label: 'Борьба с грызунами'),
    EpidemicRiskOption(value: 'sewage_contact', label: 'Контакт со сточными водами'),
    EpidemicRiskOption(value: 'pathogen_cultures', label: 'Работа с культурами возбудителей'),
    EpidemicRiskOption(value: 'infectious_patient_contact', label: 'Контакт с инфекционными пациентами'),
    EpidemicRiskOption(value: 'biological_material', label: 'Работа с биологическим материалом'),
    EpidemicRiskOption(value: 'fieldwork_in_forest', label: 'Работа в лесной местности'),
    EpidemicRiskOption(value: 'tick_exposure', label: 'Риск контакта с клещами'),
  ];

  static const outdoorActivities = <EpidemicRiskOption>[
    EpidemicRiskOption(value: 'forest', label: 'Пребывание в лесу'),
    EpidemicRiskOption(value: 'hunting', label: 'Охота'),
    EpidemicRiskOption(value: 'camping', label: 'Кемпинг и палаточный отдых'),
    EpidemicRiskOption(value: 'fishing', label: 'Рыбалка'),
    EpidemicRiskOption(value: 'hiking', label: 'Походы'),
    EpidemicRiskOption(value: 'agricultural_work', label: 'Работы на сельскохозяйственных территориях'),
  ];

  static const animalContacts = <EpidemicRiskOption>[
    EpidemicRiskOption(value: 'wild_animals', label: 'Дикие животные'),
    EpidemicRiskOption(value: 'rodents', label: 'Грызуны'),
    EpidemicRiskOption(value: 'livestock', label: 'Сельскохозяйственные животные'),
    EpidemicRiskOption(value: 'pets', label: 'Домашние животные'),
    EpidemicRiskOption(value: 'ticks', label: 'Клещи'),
    EpidemicRiskOption(value: 'mosquitoes', label: 'Комары'),
  ];

  static const contactDiseases = <EpidemicRiskOption>[
    EpidemicRiskOption(value: 'measles', label: 'Корь'),
    EpidemicRiskOption(value: 'hepatitis_a', label: 'Гепатит A'),
    EpidemicRiskOption(value: 'hepatitis_b', label: 'Гепатит B'),
    EpidemicRiskOption(value: 'diphtheria', label: 'Дифтерия'),
    EpidemicRiskOption(value: 'meningococcal', label: 'Менингококковая инфекция'),
    EpidemicRiskOption(value: 'polio', label: 'Полиомиелит'),
    EpidemicRiskOption(value: 'varicella', label: 'Ветряная оспа'),
    EpidemicRiskOption(value: 'rabies', label: 'Бешенство'),
    EpidemicRiskOption(value: 'other', label: 'Другая инфекция'),
  ];

  static const medicalRiskFactors = <EpidemicRiskOption>[
    EpidemicRiskOption(value: 'chronic_lung_disease', label: 'Хронические заболевания лёгких'),
    EpidemicRiskOption(value: 'cardiovascular_disease', label: 'Сердечно-сосудистые заболевания'),
    EpidemicRiskOption(value: 'diabetes', label: 'Сахарный диабет'),
    EpidemicRiskOption(value: 'obesity', label: 'Ожирение'),
    EpidemicRiskOption(value: 'immunodeficiency', label: 'Иммунодефицитные состояния'),
    EpidemicRiskOption(value: 'hiv', label: 'ВИЧ-инфекция'),
    EpidemicRiskOption(value: 'cancer', label: 'Онкологические заболевания'),
    EpidemicRiskOption(value: 'autoimmune_disease', label: 'Аутоиммунные заболевания'),
    EpidemicRiskOption(value: 'chronic_kidney_disease', label: 'Хронические заболевания почек'),
    EpidemicRiskOption(value: 'chronic_liver_disease', label: 'Хронические заболевания печени'),
    EpidemicRiskOption(value: 'asplenia', label: 'Отсутствие или нарушение функции селезёнки'),
    EpidemicRiskOption(value: 'organ_transplant', label: 'Трансплантация органов'),
  ];

  static const pastInfections = <EpidemicRiskOption>[
    EpidemicRiskOption(value: 'hepatitis_a', label: 'Гепатит A'),
    EpidemicRiskOption(value: 'hepatitis_b', label: 'Гепатит B'),
    EpidemicRiskOption(value: 'measles', label: 'Корь'),
    EpidemicRiskOption(value: 'varicella', label: 'Ветряная оспа'),
    EpidemicRiskOption(value: 'mumps', label: 'Эпидемический паротит'),
    EpidemicRiskOption(value: 'rubella', label: 'Краснуха'),
    EpidemicRiskOption(value: 'pertussis', label: 'Коклюш'),
    EpidemicRiskOption(value: 'tuberculosis', label: 'Туберкулёз'),
    EpidemicRiskOption(value: 'other', label: 'Другая инфекция'),
  ];

  static const knownVaccinations = <EpidemicRiskOption>[
    EpidemicRiskOption(value: 'hepatitis_b', label: 'Гепатит B'),
    EpidemicRiskOption(value: 'tetanus', label: 'Столбняк'),
    EpidemicRiskOption(value: 'diphtheria', label: 'Дифтерия'),
    EpidemicRiskOption(value: 'measles', label: 'Корь'),
    EpidemicRiskOption(value: 'mumps', label: 'Паротит'),
    EpidemicRiskOption(value: 'rubella', label: 'Краснуха'),
    EpidemicRiskOption(value: 'polio', label: 'Полиомиелит'),
    EpidemicRiskOption(value: 'influenza', label: 'Грипп'),
    EpidemicRiskOption(value: 'pneumococcus', label: 'Пневмококковая инфекция'),
    EpidemicRiskOption(value: 'tick_borne_encephalitis', label: 'Клещевой энцефалит'),
    EpidemicRiskOption(value: 'covid_19', label: 'COVID-19'),
  ];
}
