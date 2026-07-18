import 'package:familysafecircle/core/di/injection.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/widgets/async_state_views.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/family/domain/repositories/family_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

class _InviteData {
  const _InviteData({required this.code, required this.circleName});
  final String code;
  final String circleName;
}

Future<_InviteData> _loadInviteData(String circleId) async {
  final repo = sl<FamilyRepository>();
  final codeResult = await repo.getInviteCode(circleId);
  final circleResult = await repo.getCircle(circleId);
  final code = codeResult.fold((_) => 'HALO-XXXX', (c) => c);
  final circleName = circleResult.fold(
    (_) => 'My Circle',
    (c) => c?.name ?? 'My Circle',
  );
  return _InviteData(code: code, circleName: circleName);
}

int _seedFromCode(String code) =>
    code.codeUnits.fold(0, (a, b) => (a * 31 + b) & 0x7fffffff);

class InvitePage extends StatefulWidget {
  const InvitePage({super.key, this.joinMode = false});

  final bool joinMode;

  @override
  State<InvitePage> createState() => _InvitePageState();
}

class _InvitePageState extends State<InvitePage> {
  final _codeController = TextEditingController();
  var _joining = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    final auth = context.read<AuthBloc>().state;
    if (auth is! AuthAuthenticated) return;
    final code = _codeController.text.trim();
    if (code.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid invite code')),
      );
      return;
    }
    setState(() => _joining = true);
    final result = await sl<FamilyRepository>().joinCircleByCode(
      code: code,
      userId: auth.user.id,
      memberName: auth.user.name,
    );
    if (!mounted) return;
    setState(() => _joining = false);
    result.fold(
      (f) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(f.message ?? 'Join failed')),
      ),
      (circle) {
        context.read<AuthBloc>().add(AuthSwitchCircleRequested(circle.id));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Joined ${circle.name}')),
        );
        Navigator.of(context).maybePop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.joinMode) {
      final text = Theme.of(context).textTheme;
      return Scaffold(
        appBar: AppBar(title: const Text('Join a circle')),
        body: ListView(
          padding: const EdgeInsets.all(Sp.s20),
          children: [
            Text('Enter invite code', style: text.titleMedium),
            const SizedBox(height: Sp.s12),
            TextField(
              controller: _codeController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                hintText: 'ABC123',
                prefixIcon: Icon(Icons.vpn_key_rounded, size: 20),
              ),
            ),
            const SizedBox(height: Sp.s24),
            PrimaryButton(
              label: _joining ? 'Joining…' : 'Join circle',
              onPressed: _joining ? null : _join,
            ),
          ],
        ),
      );
    }

    final auth = context.watch<AuthBloc>().state;
    if (auth is! AuthAuthenticated || auth.user.activeCircleId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Invite to circle')),
        body: const EmptyView(
          title: 'No circle yet',
          subtitle: 'Create or join a circle before inviting members.',
          icon: Icons.group_off_rounded,
        ),
      );
    }

    return FutureBuilder<_InviteData>(
      future: _loadInviteData(auth.user.activeCircleId!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: const Text('Invite to circle')),
            body: const LoadingView(message: 'Loading invite code…'),
          );
        }
        final data = snapshot.data ??
            const _InviteData(code: 'HALO-XXXX', circleName: 'My Circle');
        return _InviteBody(code: data.code, circleName: data.circleName);
      },
    );
  }
}

class _InviteBody extends StatelessWidget {
  const _InviteBody({required this.code, required this.circleName});
  final String code;
  final String circleName;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Invite to circle')),
      body: ListView(
        padding: const EdgeInsets.all(Sp.s20),
        children: [
          Container(
            padding: const EdgeInsets.all(Sp.s24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(Rd.lg),
              boxShadow: t.e2,
            ),
            child: Column(
              children: [
                CustomPaint(
                  size: const Size(200, 200),
                  painter: _FauxQrPainter(_seedFromCode(code)),
                ),
                const SizedBox(height: Sp.s16),
                Text(
                  circleName,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF171A2E),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Scan to join the circle',
                  style: TextStyle(fontSize: 12.5, color: Color(0xFF5A5F73)),
                ),
              ],
            ),
          ),
          const SizedBox(height: Sp.s24),
          AnimatedScaleButton(
            onTap: () {
              Clipboard.setData(ClipboardData(text: code));
              HapticFeedback.mediumImpact();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Invite code copied')),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: Sp.s16),
              decoration: BoxDecoration(
                color: t.primaryContainer,
                borderRadius: BorderRadius.circular(Rd.md),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    code,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 4,
                      color: t.onPrimaryContainer,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: Sp.s12),
                  Icon(Icons.copy_rounded, size: 20, color: t.onPrimaryContainer),
                ],
              ),
            ),
          ),
          const SizedBox(height: Sp.s16),
          PrimaryButton(
            label: 'Share invite link',
            icon: Icons.ios_share_rounded,
            onPressed: () => Share.share('Join my FamilySafeCircle with code $code'),
          ),
          const SizedBox(height: Sp.s32),
          const SectionHeader('Pending invitations'),
          const SizedBox(height: Sp.s12),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Sp.s16),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.mail_outline_rounded, size: 32, color: t.textTertiary),
                  const SizedBox(height: Sp.s8),
                  Text('No pending invites', style: text.titleSmall),
                  const SizedBox(height: 4),
                  Text(
                    'Invitations you send will appear here.',
                    style: text.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FauxQrPainter extends CustomPainter {
  _FauxQrPainter(this.seed);
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF171A2E);
    const n = 21;
    final cell = size.width / n;
    var s = seed;
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        s = (s * 1103515245 + 12345) & 0x7fffffff;
        final corner = (x < 7 && y < 7) || (x >= n - 7 && y < 7) || (x < 7 && y >= n - 7);
        if (corner) continue;
        if (s % 100 < 42) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x * cell, y * cell, cell * .85, cell * .85),
              Radius.circular(cell * .25),
            ),
            paint,
          );
        }
      }
    }
    void finder(double ox, double oy) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(ox, oy, cell * 7, cell * 7),
          Radius.circular(cell * 1.6),
        ),
        Paint()
          ..color = const Color(0xFF171A2E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = cell * .9,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(ox + cell * 2, oy + cell * 2, cell * 3, cell * 3),
          Radius.circular(cell * .8),
        ),
        Paint()..color = const Color(0xFF5A5FF0),
      );
    }

    finder(0, 0);
    finder(size.width - cell * 7, 0);
    finder(0, size.height - cell * 7);
  }

  @override
  bool shouldRepaint(_FauxQrPainter oldDelegate) => oldDelegate.seed != seed;
}
