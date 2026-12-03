
import 'package:flutter/material.dart';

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

    if (result != null) {
      setState(() => members.add(result));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          Text(
            'Семья',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Заботьтесь о здоровье близких в одном месте',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.circular(22),
            ),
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
                  'У вас ${members.length} профиля. '
                  'Добавляйте близких, чтобы следить за их обследованиями и вакцинацией.',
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
          ),

          const SizedBox(height: 28),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Семейные профили',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              Text(
                '${members.length}',
                style: TextStyle(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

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

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: colors.secondaryContainer.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(18),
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
                    'Создавая семейные профили, вы сможете '
                    'отдельно хранить медицинскую информацию каждого близкого. '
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

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant),
      ),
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
                const SizedBox(height: 4),
                Text(
                  '${member.relation} • ${member.age}',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                showDragHandle: true,
                builder: (sheetContext) => SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          member.name,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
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
                            Navigator.pop(sheetContext);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Редактирование будет добавлено позже',
                                ),
                              ),
                            );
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
                            Navigator.pop(sheetContext);
                            setState(() => members.remove(member));
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
    );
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
  final nameController = TextEditingController();
  final ageController = TextEditingController();

  String relation = 'Ребёнок';

  @override
  void dispose() {
    nameController.dispose();
    ageController.dispose();
    super.dispose();
  }

  void _save() {
    final name = nameController.text.trim();
    final age = ageController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите имя участника')),
      );
      return;
    }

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
    final colors = Theme.of(context).colorScheme;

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
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Новый семейный профиль',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Имя и фамилия',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: relation,
              decoration: const InputDecoration(
                labelText: 'Кем приходится',
                prefixIcon: Icon(Icons.family_restroom_outlined),
              ),
              items: const [
                DropdownMenuItem(value: 'Ребёнок', child: Text('Ребёнок')),
                DropdownMenuItem(value: 'Мама', child: Text('Мама')),
                DropdownMenuItem(value: 'Папа', child: Text('Папа')),
                DropdownMenuItem(value: 'Супруг/супруга', child: Text('Супруг/супруга')),
                DropdownMenuItem(value: 'Другой родственник', child: Text('Другой родственник')),
              ],
              onChanged: (value) {
                setState(() => relation = value ?? 'Ребёнок');
              },
            ),
            const SizedBox(height: 14),
            TextField(
              controller: ageController,
              decoration: const InputDecoration(
                labelText: 'Возраст',
                hintText: 'Например, 8 лет',
                prefixIcon: Icon(Icons.cake_outlined),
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
    );
  }
}
