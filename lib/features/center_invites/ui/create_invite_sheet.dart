import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/i18n/l10n_extension.dart';
import '../../../core/ui/sheet_insets.dart';
import '../data/center_invites_repository.dart';

/// Making an invitation link.
///
/// Three questions and none of them required. **There is no duration**: the
/// owner decided a link lasts until somebody deactivates it, because the case
/// it is for is a QR printed and taped up at the centre. The exception is a
/// link without approval, which expires after a fixed time; the switch's
/// helper says so. The role is not asked either: whoever joins through a link
/// is a volunteer, always.
class CreateInviteSheet extends StatefulWidget {
  const CreateInviteSheet({super.key});

  static Future<InviteDraft?> show(BuildContext context) =>
      showModalBottomSheet<InviteDraft>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => const CreateInviteSheet(),
      );

  /// The server's own bounds, repeated only to say so before sending.
  static const maxUsesLimit = 10000;

  @override
  State<CreateInviteSheet> createState() => _CreateInviteSheetState();
}

class _CreateInviteSheetState extends State<CreateInviteSheet> {
  final _formKey = GlobalKey<FormState>();
  final _label = TextEditingController();
  final _maxUses = TextEditingController();

  /// On by default: a link that turns into accounts with nobody looking is a
  /// decision somebody has to make on purpose.
  bool _requiresApproval = true;

  @override
  void dispose() {
    _label.dispose();
    _maxUses.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final label = _label.text.trim();
    final maxUses = _maxUses.text.trim();
    Navigator.of(context).pop((
      label: label.isEmpty ? null : label,
      maxUses: maxUses.isEmpty ? null : int.parse(maxUses),
      requiresApproval: _requiresApproval,
    ));
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(
      left: 16,
      right: 16,
      top: 16,
      bottom: sheetBottomInset(context),
    ),
    child: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.inviteCreateTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _label,
            maxLength: 120,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: context.l10n.inviteLabelLabel,
              helperText: context.l10n.inviteLabelHelper,
              helperMaxLines: 2,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _maxUses,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: context.l10n.inviteMaxUsesLabel,
              helperText: context.l10n.inviteMaxUsesHelper,
            ),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) return null;
              final uses = int.tryParse(text);
              return uses == null ||
                      uses < 1 ||
                      uses > CreateInviteSheet.maxUsesLimit
                  ? context.l10n.inviteMaxUsesInvalid
                  : null;
            },
          ),
          const SizedBox(height: 4),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _requiresApproval,
            onChanged: (value) => setState(() => _requiresApproval = value),
            title: Text(context.l10n.inviteRequiresApprovalLabel),
            subtitle: Text(context.l10n.inviteRequiresApprovalHelper),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: _submit,
              child: Text(context.l10n.inviteCreateAction),
            ),
          ),
        ],
      ),
    ),
  );
}
