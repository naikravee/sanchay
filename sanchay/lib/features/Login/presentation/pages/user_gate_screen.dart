import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sanchay/features/Login/presentation/bloc/user_event.dart';

import '../bloc/user_bloc.dart';
import '../bloc/user_state.dart';
import 'username_setup_screen.dart';

class UserGateScreen extends StatelessWidget {
  const UserGateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UserBloc, UserState>(
      listener: (context, state) {
        if (state is UserReady || state is UserCreated) {
          context.goNamed('dashboard');
        }
      },
      builder: (context, state) {
        if (state is UserNotFound) {
          return const UsernameSetupScreen();
        }

        if (state is UserError) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Unable to load your profile.'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      context.read<UserBloc>().add(
                            const CheckUserStatus(),
                          );
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
    );
  }
}