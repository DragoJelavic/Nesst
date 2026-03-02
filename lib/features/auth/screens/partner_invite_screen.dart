import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants.dart';
import '../../../core/strings.dart';
import '../../../core/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/couple_provider.dart';

/// Partner invite / profile setup screen.
///
/// Flow:
/// 1. If user already has coupleId + name + gender → redirect to /home
/// 2. If user has coupleId but missing name/gender → show profile setup
/// 3. Otherwise → show create/join options
class PartnerInviteScreen extends ConsumerStatefulWidget {
  const PartnerInviteScreen({super.key});

  @override
  ConsumerState<PartnerInviteScreen> createState() =>
      _PartnerInviteScreenState();
}

enum _InviteStep { initial, created, joining, profileSetup }

class _PartnerInviteScreenState extends ConsumerState<PartnerInviteScreen> {
  _InviteStep _step = _InviteStep.initial;
  String? _inviteCode;
  String? _coupleId;
  bool _isLoading = false;
  String? _errorMessage;

  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  String _selectedGender = 'M';

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  /// Check if user already has couple + profile set up.
  void _checkUserState(AsyncValue<dynamic> userAsync) {
    final user = userAsync.valueOrNull;
    if (user == null) return;

    // Already fully set up — go home
    if (user.coupleId != null &&
        user.name != null &&
        user.name!.isNotEmpty &&
        user.gender != null &&
        user.gender!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go('/home');
      });
      return;
    }

    // Has couple but needs profile setup
    if (user.coupleId != null && _step != _InviteStep.profileSetup) {
      setState(() {
        _coupleId = user.coupleId;
        _step = _InviteStep.profileSetup;
        if (user.name != null && user.name!.isNotEmpty) {
          _nameController.text = user.name!;
        }
      });
      return;
    }
  }

  Future<void> _createCouple() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final createCouple = ref.read(createCoupleProvider);
      final code = await createCouple();

      // Re-fetch user to get coupleId
      ref.invalidate(currentUserProvider);
      final user = await ref.read(currentUserProvider.future);

      setState(() {
        _inviteCode = code;
        _coupleId = user?.coupleId;
        _step = _InviteStep.created;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = S.authError;
      });
    }
  }

  Future<void> _joinCouple() async {
    final code = _codeController.text.trim().toUpperCase();
    if (code.length != 6) {
      setState(() => _errorMessage = S.invalidCode);
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final joinCouple = ref.read(joinCoupleProvider);
      await joinCouple(code);

      // Refresh user state
      ref.invalidate(currentUserProvider);

      setState(() {
        _step = _InviteStep.profileSetup;
        _isLoading = false;
      });
    } on PostgrestException catch (e) {
      setState(() {
        _isLoading = false;
        if (e.message.contains('already') || e.code == '23505') {
          _errorMessage = S.codeUsed;
        } else {
          _errorMessage = S.invalidCode;
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = S.invalidCode;
      });
    }
  }

  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorMessage = S.fieldRequiredName);
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final updateProfile = ref.read(updateProfileProvider);
      await updateProfile(name: name, gender: _selectedGender);

      ref.invalidate(currentUserProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.profileSaved),
            backgroundColor: AppColors.success,
          ),
        );
        context.go('/home');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = S.authError;
      });
    }
  }

  void _shareCode() {
    if (_inviteCode == null) return;
    HapticFeedback.mediumImpact();
    Share.share('${S.shareMessage}\n${S.enterCode} $_inviteCode');
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);

    // Check user state for auto-navigation
    _checkUserState(userAsync);

    // Watch for partner joining if we have a coupleId and are on created step
    if (_step == _InviteStep.created && _coupleId != null) {
      final partnerJoined = ref.watch(partnerJoinedProvider(_coupleId!));
      partnerJoined.whenData((joined) {
        if (joined && _step == _InviteStep.created) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() => _step = _InviteStep.profileSetup);
            }
          });
        }
      });
    }

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.faithBg,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Column(
              children: [
                const SizedBox(height: 60),

                // Logo
                Text(
                  'Nesst',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 40,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brand,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  S.appSubtitle,
                  style: AppTheme.faithPatronage,
                ),
                const SizedBox(height: 48),

                // Main content card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: _buildStepContent(),
                ),

                // Error message
                if (_errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.base),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.base,
                      vertical: AppSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.pulse.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline,
                            color: AppColors.pulse, size: 20),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(
                              color: AppColors.pulse,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_step) {
      case _InviteStep.initial:
        return _buildInitialStep();
      case _InviteStep.created:
        return _buildCreatedStep();
      case _InviteStep.joining:
        return _buildJoiningStep();
      case _InviteStep.profileSetup:
        return _buildProfileSetup();
    }
  }

  /// Initial step: create or join options.
  Widget _buildInitialStep() {
    return Column(
      children: [
        // Header
        Text(
          S.connectPartner,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.brand,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          S.createNestSubtitle,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.gray,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),

        // Create couple button
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            onPressed: _isLoading ? null : _createCouple,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.button),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.card,
                    ),
                  )
                : const Text(
                    S.createNest,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),

        // Join existing couple
        TextButton(
          onPressed: () => setState(() {
            _step = _InviteStep.joining;
            _errorMessage = null;
          }),
          child: const Text(
            S.joinHere,
            style: TextStyle(
              color: AppColors.accent,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  /// After creating couple — shows invite code.
  Widget _buildCreatedStep() {
    return Column(
      children: [
        const Text(
          S.yourInviteCode,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.brand,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),

        // Invite code display
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.lg,
          ),
          decoration: BoxDecoration(
            color: AppColors.faithBg,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: AppColors.faithWarm,
              width: 1.5,
            ),
          ),
          child: Text(
            _inviteCode ?? '',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              fontFamily: 'Courier',
              letterSpacing: 4,
              color: AppColors.brand,
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Share button
        SizedBox(
          width: double.infinity,
          height: 48,
          child: FilledButton.icon(
            onPressed: _shareCode,
            icon: const Icon(Icons.share_rounded, size: 20),
            label: const Text(
              S.shareCode,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.button),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Waiting indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.gray.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Text(
              S.waitingForPartner,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.gray,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Join flow — enter invite code.
  Widget _buildJoiningStep() {
    return Column(
      children: [
        const Text(
          S.connectPartner,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.brand,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.sm),
        const Text(
          S.enterCode,
          style: TextStyle(
            fontSize: 14,
            color: AppColors.gray,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),

        // Code input field
        TextField(
          controller: _codeController,
          textAlign: TextAlign.center,
          textCapitalization: TextCapitalization.characters,
          maxLength: 6,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            fontFamily: 'Courier',
            letterSpacing: 4,
            color: AppColors.brand,
          ),
          decoration: InputDecoration(
            counterText: '',
            hintText: '------',
            hintStyle: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              fontFamily: 'Courier',
              letterSpacing: 4,
              color: AppColors.gray.withValues(alpha: 0.3),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: const BorderSide(color: AppColors.faithWarm),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: const BorderSide(color: AppColors.faithWarm),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide:
                  const BorderSide(color: AppColors.accent, width: 2),
            ),
            filled: true,
            fillColor: AppColors.faithBg,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.lg,
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Join button
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            onPressed: _isLoading ? null : _joinCouple,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.button),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.card,
                    ),
                  )
                : const Text(
                    S.join,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: AppSpacing.base),

        // Back button
        TextButton(
          onPressed: () => setState(() {
            _step = _InviteStep.initial;
            _errorMessage = null;
            _codeController.clear();
          }),
          child: const Text(
            '\u2190',
            style: TextStyle(
              color: AppColors.accent,
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }

  /// Profile setup — name + gender.
  Widget _buildProfileSetup() {
    return Column(
      children: [
        const Text(
          S.profileSetup,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.brand,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),

        // Name field
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: S.name,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            filled: true,
            fillColor: AppColors.faithBg,
          ),
        ),
        const SizedBox(height: 24),

        // Gender selection
        const Text(
          S.selectGender,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.brand,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _GenderChip(
                label: S.male,
                isSelected: _selectedGender == 'M',
                color: AppColors.his,
                onTap: () => setState(() => _selectedGender = 'M'),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _GenderChip(
                label: S.female,
                isSelected: _selectedGender == 'F',
                color: AppColors.hers,
                onTap: () => setState(() => _selectedGender = 'F'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),

        // Save button
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            onPressed: _isLoading ? null : _saveProfile,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.button),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.card,
                    ),
                  )
                : const Text(
                    S.save,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

/// Gender selection chip widget.
class _GenderChip extends StatelessWidget {
  const _GenderChip({
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.base),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.15) : AppColors.faithBg,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isSelected ? color : AppColors.lightGray,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? color : AppColors.gray,
            ),
          ),
        ),
      ),
    );
  }
}
