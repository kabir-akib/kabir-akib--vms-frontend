import 'package:flutter/material.dart';
import '../../routing/app_routes.dart';
import '../../services/api_exception.dart';
import '../../services/auth_service.dart';
import '../../services/health_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/theme_controller.dart';
import '../../widgets/blueprint_vehicles_painter.dart';

enum _BackendState { connecting, wakingUp, ready, unavailable }

/// Automotive Engineering Blueprint / Technical Sketch Login Screen
/// for Stark Group VMS.
class LoginScreen extends StatefulWidget {
  final AuthService? authService;
  final HealthService? healthService;

  const LoginScreen({
    super.key,
    this.authService,
    this.healthService,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _isLoading = false;
  String? _errorMessage;
  _BackendState _backendState = _BackendState.connecting;
  bool _isCheckingHealth = false;

  AuthService get _authService => widget.authService ?? AuthService();
  HealthService get _healthService => widget.healthService ?? HealthService();

  @override
  void initState() {
    super.initState();
    _tryRestoreSession();
    _checkBackendReadiness();
  }

  Future<void> _checkBackendReadiness() async {
    if (_isCheckingHealth) return;
    _isCheckingHealth = true;

    if (mounted) {
      setState(() {
        _backendState = _BackendState.connecting;
      });
    }

    final initialOk = await _healthService.checkHealth(
      timeout: const Duration(seconds: 6),
    );
    if (!mounted) {
      _isCheckingHealth = false;
      return;
    }
    if (initialOk) {
      setState(() => _backendState = _BackendState.ready);
      _isCheckingHealth = false;
      return;
    }

    setState(() => _backendState = _BackendState.wakingUp);

    const retryDelays = [4, 5, 6, 8, 10, 10];
    for (final delaySeconds in retryDelays) {
      await Future.delayed(Duration(seconds: delaySeconds));
      if (!mounted) {
        _isCheckingHealth = false;
        return;
      }
      final ok = await _healthService.checkHealth(
        timeout: const Duration(seconds: 10),
      );
      if (!mounted) {
        _isCheckingHealth = false;
        return;
      }
      if (ok) {
        setState(() => _backendState = _BackendState.ready);
        _isCheckingHealth = false;
        return;
      }
    }

    if (mounted) {
      setState(() => _backendState = _BackendState.unavailable);
    }
    _isCheckingHealth = false;
  }

  Future<void> _tryRestoreSession() async {
    if (_authService.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.pushReplacementNamed(context, AppRoutes.shell);
        }
      });
      return;
    }

    final restored = await _authService.restoreSession();
    if (restored && mounted) {
      Navigator.pushReplacementNamed(context, AppRoutes.shell);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_backendState != _BackendState.ready) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _authService.login(
        email: _emailController.text,
        password: _passwordController.text,
        rememberMe: _rememberMe,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);
      Navigator.pushReplacementNamed(context, AppRoutes.shell);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = _formatLoginError(e);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to sign in right now. Please try again.';
      });
    }
  }

  String _formatLoginError(ApiException exception) {
    if (exception.statusCode == 401) {
      return 'Invalid email or password. Please check your credentials and try again.';
    }
    if (exception.fieldErrors != null && exception.fieldErrors!.isNotEmpty) {
      return exception.fieldErrors!.values.first;
    }
    return exception.userMessage;
  }

  @override
  Widget build(BuildContext context) {
    final mode = ThemeController.instance.currentMode;
    final isDay = mode == AppThemeMode.day;

    // Blueprint canvas background adapts to active theme
    final canvasStart = isDay ? const Color(0xFF1A2B3C) : AppColors.deepNavy;
    final canvasEnd = isDay ? const Color(0xFF243B52) : AppColors.steelBlue;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [canvasStart, canvasEnd],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth >= 960;

              return Column(
                children: [
                  // Top bar with Theme Selector
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 36 : 16,
                      vertical: 14,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        _buildThemeSelectorBar(),
                      ],
                    ),
                  ),

                  // Main Content
                  Expanded(
                    child: isDesktop
                        ? Padding(
                            padding: const EdgeInsets.fromLTRB(40, 0, 40, 28),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  flex: 11,
                                  child: _buildBlueprintHero(isCompact: false),
                                ),
                                const SizedBox(width: 36),
                                SizedBox(
                                  width: 440,
                                  child: SingleChildScrollView(
                                    child: _buildLoginCard(),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 480),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _buildBlueprintHero(isCompact: true),
                                    const SizedBox(height: 20),
                                    _buildLoginCard(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildThemeSelectorBar() {
    final current = ThemeController.instance.currentMode;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Icon(
          Icons.palette_outlined,
          size: 16,
          color: AppColors.textLightSecondary,
        ),
        const SizedBox(width: 2),
        for (final mode in AppThemeMode.values)
          InkWell(
            onTap: () => ThemeController.instance.setTheme(mode),
            borderRadius: BorderRadius.circular(18),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: current == mode
                    ? AppColors.primaryAction.withValues(alpha: 0.25)
                    : Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: current == mode
                      ? AppColors.primaryAction
                      : Colors.white.withValues(alpha: 0.18),
                  width: current == mode ? 1.4 : 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    mode.icon,
                    size: 13,
                    color: current == mode
                        ? AppColors.primaryActionHover
                        : AppColors.textLightSecondary,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    mode.label.replaceAll(' Mode', ''),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          current == mode ? FontWeight.w700 : FontWeight.w500,
                      color: current == mode
                          ? Colors.white
                          : AppColors.textLightSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBlueprintHero({required bool isCompact}) {
    final sketchHeight = isCompact ? 150.0 : 250.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Brand Header
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primaryAction.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.primaryAction.withValues(alpha: 0.45),
                ),
              ),
              child: Icon(
                Icons.directions_car_filled,
                color: AppColors.primaryActionHover,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'STARK ',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'GROUP',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                        color: AppColors.primaryActionHover,
                      ),
                    ),
                  ],
                ),
                Text(
                  'Enterprise Solutions',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textLightSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: isCompact ? 14 : 24),

        // Headline
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Welcome ',
              style: TextStyle(
                fontSize: isCompact ? 28 : 38,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1.1,
              ),
            ),
            Text(
              'Back!',
              style: TextStyle(
                fontSize: isCompact ? 28 : 38,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryActionHover,
                height: 1.1,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Vehicle Management System',
          style: TextStyle(
            fontSize: isCompact ? 16 : 20,
            fontWeight: FontWeight.w500,
            color: AppColors.textLight,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              width: 3,
              height: 16,
              decoration: BoxDecoration(
                color: AppColors.primaryActionHover,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Smart Fleet. Smarter Management.',
                style: TextStyle(
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                  color: AppColors.textLightSecondary,
                ),
              ),
            ),
          ],
        ),

        if (!isCompact) ...[
          const SizedBox(height: 22),
          // 4 Feature Highlights
          Wrap(
            spacing: 24,
            runSpacing: 12,
            children: [
              _buildFeatureItem(Icons.directions_car_outlined, 'Manage\nVehicles'),
              _buildFeatureItem(Icons.build_outlined, 'Track\nMaintenance'),
              _buildFeatureItem(Icons.description_outlined, 'Monitor\nDocuments'),
              _buildFeatureItem(Icons.verified_user_outlined, 'Ensure\nCompliance'),
            ],
          ),
        ],

        SizedBox(height: isCompact ? 14 : 20),

        // Automotive Engineering Blueprint / Technical Sketch
        Container(
          height: sketchHeight,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.primaryAction.withValues(alpha: 0.28),
            ),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.18),
                AppColors.primaryAction.withValues(alpha: 0.08),
              ],
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: CustomPaint(
              painter: BlueprintVehiclesPainter(
                lineColor: AppColors.primaryActionHover,
                accentColor: AppColors.primaryAction,
                gridColor: AppColors.primaryActionHover,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureItem(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primaryAction.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppColors.primaryAction.withValues(alpha: 0.3),
            ),
          ),
          child: Icon(icon, size: 18, color: AppColors.primaryActionHover),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            height: 1.25,
            color: AppColors.textLightSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primaryAction.withValues(alpha: 0.4),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            offset: const Offset(0, 12),
            blurRadius: 32,
            spreadRadius: -4,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Automotive Header Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
            decoration: BoxDecoration(
              color: AppColors.deepNavy,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(15),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.steelBlue,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.darkBorder),
                  ),
                  child: Icon(
                    Icons.local_shipping_outlined,
                    color: AppColors.primaryActionHover,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'STARK GROUP',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.6,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'VMS',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryActionHover,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Vehicle Management System',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textLightSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Form Body
          Padding(
            padding: const EdgeInsets.all(28),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Sign In to Your Account',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Access your fleet management dashboard',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Email Field
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                      hintText: 'admin@starkgroup.com',
                      prefixIcon: Icon(Icons.email_outlined, size: 20),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your email address';
                      }
                      if (!value.contains('@')) {
                        return 'Please enter a valid email address';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Password Field
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      hintText: 'Enter your password',
                      prefixIcon: const Icon(Icons.lock_outline, size: 20),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password';
                      }
                      return null;
                    },
                    onFieldSubmitted: (_) => _handleLogin(),
                  ),
                  const SizedBox(height: 12),

                  // Remember Me Row
                  Row(
                    children: [
                      SizedBox(
                        height: 24,
                        width: 24,
                        child: Checkbox(
                          value: _rememberMe,
                          activeColor: AppColors.primaryAction,
                          onChanged: (val) {
                            setState(() => _rememberMe = val ?? false);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Remember session on this device',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  if (_errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.errorBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.error.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 18,
                            color: AppColors.error,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.error,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Sign In Button
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryAction,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: (_isLoading ||
                            _backendState != _BackendState.ready)
                        ? null
                        : _handleLogin,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.login, size: 18),
                              SizedBox(width: 8),
                              Text(
                                'Sign In to Fleet Portal',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                  ),

                  const SizedBox(height: 14),
                  _buildBackendStatusBanner(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackendStatusBanner() {
    final isReady = _backendState == _BackendState.ready;
    final isError = _backendState == _BackendState.unavailable;

    final message = switch (_backendState) {
      _BackendState.connecting => 'Connecting to server...',
      _BackendState.wakingUp => 'Waking up server, please wait...',
      _BackendState.ready => 'Server Ready  |  Connected',
      _BackendState.unavailable =>
        'Server is currently unavailable. Please try again.',
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isError
            ? AppColors.errorBg
            : isReady
                ? AppColors.statusActiveBg
                : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isError
              ? AppColors.error.withValues(alpha: 0.35)
              : isReady
                  ? AppColors.statusActiveText.withValues(alpha: 0.3)
                  : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          if (isError)
            Icon(Icons.cloud_off_outlined, size: 18, color: AppColors.error)
          else if (isReady)
            Icon(
              Icons.circle,
              size: 10,
              color: AppColors.statusActiveDot,
            )
          else
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primaryAction,
              ),
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 12.5,
                color: isError
                    ? AppColors.error
                    : isReady
                        ? AppColors.statusActiveText
                        : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (isError)
            TextButton(
              onPressed: _checkBackendReadiness,
              style: TextButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Retry'),
            ),
        ],
      ),
    );
  }
}
