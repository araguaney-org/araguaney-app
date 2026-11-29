import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_error_mapper.dart';
import '../../../core/api/generated/models/center_out.dart';
import '../../../core/api/generated/models/user_out.dart';
import '../../../core/i18n/l10n_extension.dart';
import '../../centers/data/centers_providers.dart';
import '../../centers/data/centers_repository.dart';
import '../../team/data/team_repository.dart';
import '../data/users_providers.dart';
import '../data/users_repository.dart';
import 'invite_user_view.dart';
import 'user_record_view.dart';

/// The platform's people, beyond one centre.
///
/// **The server filters by centre, role and activity; it does not search by
/// text.** So the field at the top is not a search: it trims what has already
/// been brought, and it says so. Calling it «search» would make people believe
/// a name that does not show up does not exist, when it may be on the next
/// page.
class UsersListView extends ConsumerStatefulWidget {
  const UsersListView({super.key});

  static Route<void> route() =>
      MaterialPageRoute<void>(builder: (_) => const UsersListView());

  @override
  ConsumerState<UsersListView> createState() => _UsersListViewState();
}

class _UsersListViewState extends ConsumerState<UsersListView> {
  final _filter = TextEditingController();

  String? _centerId;
  String? _centerRole;
  bool? _isActive;
  String _query = '';

  /// The search waits for the typing to pause, so a name is one request and
  /// not one per letter.
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _filter.dispose();
    super.dispose();
  }

  void _onTyped(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _query = value.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final filter = (
      centerId: _centerId,
      centerRole: _centerRole,
      isActive: _isActive,
      query: _query.isEmpty ? null : _query,
    );
    final users = ref.watch(usersPageProvider(filter));
    final centers = switch (ref.watch(centersProvider).value) {
      CentersRead(:final value) => value,
      _ => const <CenterOut>[],
    };

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.usersTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.of(context).push(InviteUserView.route());
          ref.invalidate(usersPageProvider(filter));
        },
        icon: const Icon(Icons.person_add_alt),
        label: Text(context.l10n.userInviteTitle),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              controller: _filter,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                labelText: context.l10n.usersFilterLabel,
                helperText: context.l10n.usersFilterHelper,
              ),
              onChanged: _onTyped,
            ),
          ),
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                for (final role in const [
                  'volunteer',
                  'coordinator',
                  'national_admin',
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(centerRoleLabel(context.l10n, role)),
                      selected: _centerRole == role,
                      onSelected: (chosen) =>
                          setState(() => _centerRole = chosen ? role : null),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(context.l10n.usersOnlyInactive),
                    selected: _isActive == false,
                    onSelected: (chosen) =>
                        setState(() => _isActive = chosen ? false : null),
                  ),
                ),
                if (centers.isNotEmpty)
                  DropdownButton<String?>(
                    value: _centerId,
                    hint: Text(context.l10n.usersAnyCenter),
                    items: [
                      DropdownMenuItem(
                        child: Text(context.l10n.usersAnyCenter),
                      ),
                      for (final center in centers)
                        DropdownMenuItem(
                          value: center.id,
                          child: Text(center.name),
                        ),
                    ],
                    onChanged: (value) => setState(() => _centerId = value),
                  ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => ref.invalidate(usersPageProvider(filter)),
              child: switch (users) {
                AsyncData(value: UsersRead(:final value)) => _List(
                  users: value,
                  centers: {
                    for (final center in centers) center.id: center.name,
                  },
                  query: _query,
                ),
                AsyncData(
                  value: UsersRefused(:final isForbidden, :final failure),
                ) =>
                  _Message(
                    isForbidden
                        ? context.l10n.usersForbidden
                        : failure.operatorMessage(context.l10n),
                  ),
                AsyncError(:final error) => _Message(
                  ApiErrorMapper.fromAny(error).operatorMessage(context.l10n),
                ),
                _ => const Center(child: CircularProgressIndicator()),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _List extends StatelessWidget {
  const _List({
    required this.users,
    required this.centers,
    required this.query,
  });

  final List<UserOut> users;
  final Map<String, String> centers;

  /// What was searched, to say it when nothing matched.
  final String query;

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) {
      return _Message(
        query.isNotEmpty
            ? context.l10n.usersNoneMatch(query)
            : context.l10n.usersEmpty,
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 88),
      children: [
        for (final user in users)
          ListTile(
            leading: Icon(
              user.isActive ? Icons.person_outline : Icons.person_off_outlined,
            ),
            title: Text(user.fullName ?? user.username),
            subtitle: Text(
              [
                centerRoleLabel(context.l10n, user.centerRole),
                ?centers[user.centerId],
                if (!user.isActive) context.l10n.accountDisabledTag,
              ].join(' · '),
            ),
            onTap: () => Navigator.of(context).push(UserRecordView.route(user)),
          ),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(32),
    children: [Text(text, textAlign: TextAlign.center)],
  );
}
