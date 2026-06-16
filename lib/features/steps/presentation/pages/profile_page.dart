// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';

// import '../../../../core/router/route_names.dart';
// import '../../../../core/widgets/app_snackbar.dart';

// import '../../../auth/domain/enum/auth_status.dart';
// import '../../../auth/presentation/bloc/auth_bloc.dart';
// import '../../../auth/presentation/bloc/auth_event.dart';
// import '../../../auth/presentation/bloc/auth_state.dart';

// class ProfilePage extends StatelessWidget {
//   const ProfilePage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return BlocListener<AuthBloc, AuthState>(
//       listener: (context, state) {
//         if (state.status == AuthStatus.unauthenticated) {
//           context.goNamed(RouteNames.login);
//         }

//         if (state.status == AuthStatus.failure) {
//           AppSnackBar.error(context, state.message ?? 'Something went wrong');
//         }
//       },
//       child: Scaffold(
//         appBar: AppBar(centerTitle: true, title: const Text('Profile')),
//         body: BlocBuilder<AuthBloc, AuthState>(
//           builder: (context, state) {
//             final user = state.user;

//             return ListView(
//               padding: const EdgeInsets.all(20),
//               children: [
//                 const SizedBox(height: 20),

//                 Center(
//                   child: CircleAvatar(
//                     radius: 55,
//                     backgroundColor: Theme.of(
//                       context,
//                     ).colorScheme.primaryContainer,
//                     child: const Icon(Icons.person, size: 60),
//                   ),
//                 ),

//                 const SizedBox(height: 16),

//                 Center(
//                   child: Text(
//                     user?.displayName ?? user?.email.split('@').first ?? 'User',
//                     style: const TextStyle(
//                       fontSize: 24,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),

//                 const SizedBox(height: 6),

//                 Center(
//                   child: Text(
//                     user?.email ?? '',
//                     style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
//                   ),
//                 ),

//                 SizedBox(height: 100),

//                 SizedBox(
//                   height: 55,
//                   child: FilledButton.icon(
//                     icon: const Icon(Icons.logout),
//                     label: const Text('Logout'),
//                     onPressed: () {
//                       _showLogoutDialog(context);
//                     },
//                   ),
//                 ),

//                 const SizedBox(height: 12),

//                 SizedBox(
//                   height: 55,
//                   child: OutlinedButton.icon(
//                     icon: const Icon(Icons.delete_forever, color: Colors.red),
//                     label: const Text(
//                       'Delete Account',
//                       style: TextStyle(color: Colors.red),
//                     ),
//                     onPressed: () {
//                       _showDeleteDialog(context);
//                     },
//                   ),
//                 ),

//                 const SizedBox(height: 40),

//                 Center(
//                   child: Text(
//                     'StepSync v1.0.0',
//                     style: TextStyle(color: Colors.grey.shade500),
//                   ),
//                 ),
//               ],
//             );
//           },
//         ),
//       ),
//     );
//   }

//   void _showLogoutDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (_) {
//         return AlertDialog(
//           title: const Text('Logout'),
//           content: const Text('Are you sure you want to logout?'),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.pop(context);
//               },
//               child: const Text('Cancel'),
//             ),
//             FilledButton(
//               onPressed: () {
//                 Navigator.pop(context);

//                 context.read<AuthBloc>().add(LogoutRequested());

//                 AppSnackBar.success(context, 'Logged out successfully');
//               },
//               child: const Text('Logout'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   void _showDeleteDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (_) {
//         return AlertDialog(
//           title: const Text('Delete Account'),
//           content: const Text(
//             'This will permanently delete your account, Firestore records and local step data.',
//           ),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.pop(context);
//               },
//               child: const Text('Cancel'),
//             ),
//             FilledButton(
//               style: FilledButton.styleFrom(backgroundColor: Colors.red),
//               onPressed: () {
//                 Navigator.pop(context);

//                 context.read<AuthBloc>().add(DeleteAccountRequested());
//               },
//               child: const Text('Delete'),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../auth/domain/enum/auth_status.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.unauthenticated) {
          context.goNamed(RouteNames.login);
        }
        if (state.status == AuthStatus.failure) {
          AppSnackBar.error(context, state.message ?? 'Something went wrong');
        }
      },
      child: Scaffold(
        backgroundColor: cs.surface,
        appBar: AppBar(
          backgroundColor: cs.surface,
          elevation: 0,
          centerTitle: false,
          title: Text(
            'Profile',
            style: tt.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
        ),
        body: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            final user = state.user;
            final displayName =
                user?.displayName ?? user?.email.split('@').first ?? 'User';
            final email = user?.email ?? '';

              debugPrint('PROFILE USER => ${state.user?.displayName}');

            debugPrint('PROFILE EMAIL => ${state.user?.email}');

            return ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              children: [
                const SizedBox(height: 16),

                // Avatar + info
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: cs.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            displayName.isNotEmpty
                                ? displayName[0].toUpperCase()
                                : 'U',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                              color: cs.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        displayName,
                        style: tt.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: TextStyle(
                          fontSize: 14,
                          color: cs.onSurface.withValues(alpha: 0.45),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Divider label
                Text(
                  'ACCOUNT',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                    color: cs.onSurface,
                  ),
                ),

                const SizedBox(height: 10),

                // Settings tiles
                _SettingsTile(
                  icon: Icons.person_outline_rounded,
                  label: 'Display name',
                  value: displayName,
                  onTap: null,
                ),

                _SettingsTile(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: email,
                  onTap: null,
                ),

                const SizedBox(height: 32),

                Text(
                  'ACTIONS',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                    color: cs.onSurface,
                  ),
                ),

                const SizedBox(height: 10),

                // Logout tile
                _SettingsTile(
                  icon: Icons.logout_rounded,
                  label: 'Sign out',
                  onTap: () => _showLogoutDialog(context),
                ),

                // Delete tile
                _SettingsTile(
                  icon: Icons.delete_outline_rounded,
                  label: 'Delete account',
                  destructive: true,
                  onTap: () => _showDeleteDialog(context),
                ),

                const SizedBox(height: 48),

                Center(
                  child: Text(
                    'StepSync v1.0.0',
                    style: TextStyle(
                      fontSize: 12,
                      color: cs.onSurface.withValues(alpha: 0.35),
                    ),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            );
          },
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    _showConfirmDialog(
      context: context,
      title: 'Sign out',
      content: 'You will be signed out of your account.',
      confirmLabel: 'Sign out',
      onConfirm: () {
        context.read<AuthBloc>().add(LogoutRequested());
        AppSnackBar.success(context, 'Signed out');
      },
    );
  }

  void _showDeleteDialog(BuildContext context) {
    _showConfirmDialog(
      context: context,
      title: 'Delete account',
      content:
          'This permanently removes your account, all Firestore records, and local step data. This cannot be undone.',
      confirmLabel: 'Delete',
      destructive: true,
      onConfirm: () {
        context.read<AuthBloc>().add(DeleteAccountRequested());
      },
    );
  }

  void _showConfirmDialog({
    required BuildContext context,
    required String title,
    required String content,
    required String confirmLabel,
    required VoidCallback onConfirm,
    bool destructive = false,
  }) {
    final cs = Theme.of(context).colorScheme;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        content: Text(
          content,
          style: TextStyle(
            fontSize: 14,
            color: cs.onSurface.withValues(alpha: 0.6),
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: cs.onSurface.withValues(alpha: 0.5)),
            ),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            style: FilledButton.styleFrom(
              backgroundColor: destructive ? Colors.red.shade600 : cs.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback? onTap;
  final bool destructive;

  const _SettingsTile({
    required this.icon,
    required this.label,
    this.value,
    this.onTap,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = destructive ? Colors.red.shade600 : cs.onSurface;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: cs.onSurface.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color.withValues(alpha: 0.7)),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: color,
                ),
              ),
            ),
            if (value != null)
              Text(
                value!,
                style: TextStyle(
                  fontSize: 13,
                  color: cs.onSurface.withValues(alpha: 0.35),
                ),
              ),
            if (onTap != null) ...[
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: cs.onSurface.withValues(alpha: 0.25),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
