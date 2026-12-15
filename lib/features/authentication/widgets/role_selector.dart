import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../domain/user_role.dart';

/// Trekker / Guide picker for the signup form (US 1.3). A [FormField], so
/// the surrounding `Form.validate()` blocks submit until a role is chosen.
class RoleSelector extends FormField<UserRole> {
  RoleSelector({
    super.key,
    required UserRole? value,
    required ValueChanged<UserRole> onChanged,
    bool enabled = true,
  }) : super(
         initialValue: value,
         enabled: enabled,
         validator: (selected) =>
             selected == null ? 'Choose Trekker or Guide to continue' : null,
         builder: (state) {
           void choose(UserRole role) {
             state.didChange(role);
             onChanged(role);
           }

           return Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               const Text(
                 "I'm joining as",
                 style: TextStyle(
                   fontWeight: FontWeight.w600,
                   color: AppColors.navy,
                 ),
               ),
               const SizedBox(height: 8),
               Row(
                 children: [
                   for (final role in UserRole.values) ...[
                     if (role != UserRole.values.first)
                       const SizedBox(width: 12),
                     Expanded(
                       child: _RoleOption(
                         role: role,
                         selected: state.value == role,
                         enabled: enabled,
                         onTap: () => choose(role),
                       ),
                     ),
                   ],
                 ],
               ),
               if (state.hasError)
                 Padding(
                   padding: const EdgeInsets.only(top: 8, left: 4),
                   child: Text(
                     state.errorText!,
                     style: const TextStyle(
                       color: AppColors.error,
                       fontSize: 12,
                     ),
                   ),
                 ),
             ],
           );
         },
       );
}

class _RoleOption extends StatelessWidget {
  final UserRole role;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const _RoleOption({
    required this.role,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final icon = role == UserRole.trekker
        ? Icons.hiking_rounded
        : Icons.flag_circle_outlined;
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: '${role.label}. ${role.description}',
      excludeSemantics: true,
      child: Material(
        color: selected ? AppColors.sage : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: enabled ? onTap : null,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.softGrey,
                width: selected ? 2 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      icon,
                      color: selected
                          ? AppColors.primary
                          : AppColors.secondaryText,
                    ),
                    const Spacer(),
                    if (selected)
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  role.label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  role.description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.secondaryText,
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
