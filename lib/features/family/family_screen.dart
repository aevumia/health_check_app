
import 'package:flutter/material.dart';

import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';

class FamilyScreen extends StatefulWidget {
  const FamilyScreen({super.key});

  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  final List<_FamilyMember> members = [
    _FamilyMember(
      name: 'Анна Иванова',
      relation: 'Вы',
      age: '24 года',
      icon: Icons.person,
      color: const Color(0xFF247C69),
    ),
    _FamilyMember(
      name: 'Мария Иванова',
      relation: 'Мама',
      age: '52 года',
      icon: Icons.person_outline,
      color: const Color(0xFF9B83C7),
    ),
    _FamilyMember(
      name: 'Александр Иванов',
      relation: 'Папа',
      age: '55 лет',
      icon: Icons.person_outline,
      color: const Color(0xFF6594C7),
    ),
  ];

  Future<void> _addMember() async {
    final result = await showModalBottomSheet<_FamilyMember>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _AddMemberSheet(),
    );

    if (!mounted || result == null) return;

    setState(() {
      members.add(result);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Профиль «${result.name}» добавлен'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _showMemberActions(_FamilyMember member) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (sheetContext) {
        final colors = Theme.of(sheetContext).colorScheme;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  member.name,
                  style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Профиль участника семьи',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Редактировать'),
                  onTap: () {
                    Navigator.pop(sheetContext, 'edit');
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                  ),
                  title: const Text(
                    'Удалить профиль',
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext, 'delete');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || action == null) return;

    if (action == 'edit') {
      _showMessage(
        'Редактирование профилей будет добавлено позже',
      );
    } else if (action == 'delete') {
      await _confirmDelete(member);
    }
  }

  Future<void> _confirmDelete(_FamilyMember member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Удалить профиль?'),
          content: Text(
            'Профиль «${member.name}» будет удалён из семейного списка.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Отмена'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Удалить'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      members.remove(member);
    });

    _showMessage('Профиль удалён');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          const SectionHeader(
            title: 'Семья',
            subtitle: 'Заботьтесь о здоровье близких в одном месте',
          ),

          const SizedBox(height: 24),

          _buildFamilySummary(context),

          const SizedBox(height: 28),

          SectionHeader(
            title: 'Семейные профили',
            subtitle: 'Участники вашей семьи',
            trailing: StatusBadge(
              label: '${members.length}',
              color: colors.primary,
              icon: Icons.people_outline,
            ),
          ),

          const SizedBox(height: 14),

          if (members.isEmpty)
            _buildEmptyState(context)
          else
            ...members.map(
              (member) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _memberCard(context, member),
              ),
            ),

          const SizedBox(height: 8),

          SizedBox(
            height: 54,
            child: FilledButton.icon(
              onPressed: _addMember,
              icon: const Icon(Icons.person_add_alt_1_outlined),
              label: const Text('Добавить члена семьи'),
            ),
          ),

          const SizedBox(height: 24),

          _buildPrivacyNotice(context),
        ],
      ),
    );
  }

  Widget _buildFamilySummary(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 22,
      backgroundColor: colors.primary,
      borderColor: colors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.family_restroom_outlined,
            color: Colors.white,
            size: 32,
          ),

          const SizedBox(height: 14),

          const Text(
            'Семейное здоровье',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'У вас ${members.length} ${_memberWord(members.length)}. '
            'Добавляйте близких, чтобы вести их медицинские профили.',
            style: const TextStyle(
              color: Colors.white,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              _stat('${members.length}', 'Участника'),
              const SizedBox(width: 30),
              _stat('0', 'Напоминаний'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 25,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _memberCard(BuildContext context, _FamilyMember member) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 18,
      onTap: () {
        _showMessage(
          'Подробный профиль участника будет добавлен позже',
        );
      },
      child: Row(
        children: [
          CircleAvatar(
            radius: 27,
            backgroundColor: member.color.withValues(alpha: 0.13),
            child: Icon(
              member.icon,
              color: member.color,
              size: 28,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        member.relation,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Text(
                      ' • ',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        member.age,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          IconButton(
            tooltip: 'Действия с профилем',
            onPressed: () => _showMemberActions(member),
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 28,
      ),
      child: Column(
        children: [
          Icon(
            Icons.family_restroom_outlined,
            size: 42,
            color: colors.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          const Text(
            'Пока нет семейных профилей',
            style: TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Добавьте близкого человека, чтобы вести '
            'его медицинскую информацию отдельно.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyNotice(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(18),
      backgroundColor: colors.secondaryContainer.withValues(
        alpha: 0.55,
      ),
      borderColor: colors.secondaryContainer.withValues(
        alpha: 0.2,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            color: colors.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Создавая семейные профили, вы сможете отдельно '
              'хранить медицинскую информацию каждого близкого. '
              'Учитывайте согласие совершеннолетних участников '
              'на обработку их персональных данных.',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                height: 1.5,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _memberWord(int count) {
    if (count % 10 == 1 && count % 100 != 11) {
      return 'профиль';
    }

    if ([2, 3, 4].contains(count % 10) &&
        ![12, 13, 14].contains(count % 100)) {
      return 'профиля';
    }

    return 'профилей';
  }
}

class _FamilyMember {
  final String name;
  final String relation;
  final String age;
  final IconData icon;
  final Color color;

  const _FamilyMember({
    required this.name,
    required this.relation,
    required this.age,
    required this.icon,
    required this.color,
  });
}

class _AddMemberSheet extends StatefulWidget {
  const _AddMemberSheet();

  @override
  State<_AddMemberSheet> createState() => _AddMemberSheetState();
}

class _AddMemberSheetState extends State<_AddMemberSheet> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController =
      TextEditingController();

  final TextEditingController ageController =
      TextEditingController();

  String relation = 'Ребёнок';

  final List<String> relations = [
    'Ребёнок',
    'Мама',
    'Папа',
    'Супруг/супруга',
    'Другой родственник',
  ];

  @override
  void dispose() {
    nameController.dispose();
    ageController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final name = nameController.text.trim();
    final age = ageController.text.trim();

    Navigator.pop(
      context,
      _FamilyMember(
        name: name,
        relation: relation,
        age: age.isEmpty ? 'Возраст не указан' : age,
        icon: Icons.person_outline,
        color: const Color(0xFF247C69),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const SectionHeader(
                  title: 'Новый семейный профиль',
                  subtitle: 'Добавьте информацию о близком человеке',
                ),

                const SizedBox(height: 20),

                AppCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: nameController,
                        textCapitalization:
                            TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Имя и фамилия *',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Введите имя участника';
                          }

                          if (value.trim().length < 2) {
                            return 'Имя слишком короткое';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 14),

                      DropdownButtonFormField<String>(
                        initialValue: relation,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Кем приходится',
                          prefixIcon: Icon(
                            Icons.family_restroom_outlined,
                          ),
                        ),
                        items: relations.map((item) {
                          return DropdownMenuItem(
                            value: item,
                            child: Text(
                              item,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              relation = value;
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 14),

                      TextFormField(
                        controller: ageController,
                        keyboardType: TextInputType.text,
                        decoration: const InputDecoration(
                          labelText: 'Возраст',
                          hintText: 'Например, 8 лет',
                          prefixIcon: Icon(Icons.cake_outlined),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: _save,
                    child: const Text('Добавить'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
