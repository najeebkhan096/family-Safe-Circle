import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/router/routes.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/circles/presentation/bloc/circle_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class CreateCirclePage extends StatefulWidget {
  const CreateCirclePage({super.key});

  @override
  State<CreateCirclePage> createState() => _CreateCirclePageState();
}

class _CreateCirclePageState extends State<CreateCirclePage> {
  final _name = TextEditingController();
  CircleType _type = CircleType.friends;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit(UserProfile user) {
    final name = _name.text.trim();
    if (name.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a circle name')),
      );
      return;
    }
    context.read<CircleBloc>().add(
          CircleCreateRequested(
            name: name,
            ownerId: user.id,
            memberName: user.name,
            type: _type,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final auth = context.watch<AuthBloc>().state;
    final user = auth is AuthAuthenticated ? auth.user : null;

    return BlocListener<CircleBloc, CircleState>(
      listener: (context, state) {
        if (state is CircleCreated) {
          context.read<AuthBloc>().add(AuthSwitchCircleRequested(state.circle.id));
          context.go(AppRoutes.circles);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${state.circle.name} created')),
          );
        } else if (state is CircleError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Create circle')),
        body: ListView(
          padding: const EdgeInsets.all(Sp.s20),
          children: [
            Text('Circle type', style: text.titleMedium),
            const SizedBox(height: Sp.s12),
            Wrap(
              spacing: Sp.s8,
              runSpacing: Sp.s8,
              children: [
                for (final type in CircleType.values)
                  ChoiceChip(
                    label: Text(_label(type)),
                    selected: _type == type,
                    onSelected: (_) => setState(() => _type = type),
                  ),
              ],
            ),
            const SizedBox(height: Sp.s24),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                hintText: 'Circle name',
                prefixIcon: Icon(Icons.edit_rounded, size: 20),
              ),
            ),
            const SizedBox(height: Sp.s12),
            Text(
              _type == CircleType.family
                  ? 'Location sharing starts on by default.'
                  : 'Location sharing starts paused — enable when you need it.',
              style: text.bodySmall,
            ),
            const SizedBox(height: Sp.s32),
            PrimaryButton(
              label: 'Create circle',
              onPressed: user == null ? null : () => _submit(user),
            ),
          ],
        ),
      ),
    );
  }

  String _label(CircleType type) => switch (type) {
        CircleType.family => 'Family',
        CircleType.friends => 'Friends',
        CircleType.travel => 'Travel',
        CircleType.custom => 'Custom',
      };
}
